# 📁 Directory Structure
# https://chatgpt.com/c/68482f69-1f64-800d-b787-877f0ff543b3
mkdir -p squid/{conf,ssl_cert,cache}
cd squid

# Now, create the following files inside squid/:
# ✅ Dockerfile

# Save as: squid/Dockerfile

FROM ubuntu:22.04

RUN apt update && apt install -y squid openssl && rm -rf /var/lib/apt/lists/*

COPY conf/squid.conf /etc/squid/squid.conf
COPY ssl_cert/ /etc/squid/ssl_cert/

RUN chown -R proxy:proxy /etc/squid/ssl_cert /var/spool/squid

CMD ["squid", "-N", "-f", "/etc/squid/squid.conf"]

# ✅ docker-compose.yml

# Save as: squid/docker-compose.yml

version: "3.8"

services:
  squid:
    build: .
    container_name: squid-proxy
    restart: unless-stopped
    ports:
      - "3128:3128"
    volumes:
      - ./cache:/var/spool/squid
      - ./conf/squid.conf:/etc/squid/squid.conf:ro
      - ./ssl_cert:/etc/squid/ssl_cert:ro

# ✅ conf/squid.conf

# Save as: squid/conf/squid.conf

http_port 3128 ssl-bump cert=/etc/squid/ssl_cert/squid.pem key=/etc/squid/ssl_cert/squid.key

acl step1 at_step SslBump1
ssl_bump peek step1
ssl_bump bump all

cache_mem 256 MB
maximum_object_size 512 MB
cache_dir ufs /var/spool/squid 10000 16 256

access_log /var/log/squid/access.log squid
cache_log /var/log/squid/cache.log

acl all src all
http_access allow all

# ✅ ssl_cert/squid.pem

# Now generate a self-signed certificate for Squid (do this from inside the squid/ folder):

openssl req -new -newkey rsa:4096 -days 365 -nodes -x509 \
  -keyout ssl_cert/squid.key \
  -out ssl_cert/squid.crt \
  -subj "/C=XX/ST=State/L=City/O=Org/CN=squid.local"

cat ssl_cert/squid.key ssl_cert/squid.crt > ssl_cert/squid.pem

# ✅ Start the Proxy

cd squid
docker-compose up -d

# ✅ Trust the Cert (Client Side)

# Copy ssl_cert/squid.crt to your client and import it into:

#     System trust store (Linux: /usr/local/share/ca-certificates)

#     Firefox/Chrome trust store (as required)