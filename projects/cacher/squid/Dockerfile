FROM ubuntu:24.04

RUN apt update && apt install -y squid openssl && rm -rf /var/lib/apt/lists/*

# Create directories for SSL certificates and Squid cache
RUN mkdir -p /etc/squid/ssl_cert && \
    mkdir -p /var/spool/squid && \
    chown -R proxy:proxy /etc/squid/ssl_cert /var/spool/squid
# Generate a self-signed SSL certificate for Squid
RUN openssl req -new -newkey rsa:2048 -days 365 -nodes \
    -x509 -subj "/C=US/ST=State/L=City/O=Organization/CN=example.com" \
    -keyout /etc/squid/ssl_cert/squid.key \
    -out /etc/squid/ssl_cert/squid.crt && \
    cat /etc/squid/ssl_cert/squid.crt /etc/squid/ssl_cert/squid.key > /etc/squid/ssl_cert/squid.pem
# Configure Squid to use the SSL certificate
RUN echo "https_port 3128 ssl-bump cert=/etc/squid/ssl_cert/squid.pem key=/etc/squid/ssl_cert/squid.key" >> /etc/squid/squid.conf && \
    echo "http_port 3128" >> /etc/squid/squid.conf && \
    echo "acl SSL_ports port 443" >> /etc/squid/squid.conf && \
    echo "acl Safe_ports port 80" >> /etc/squid/squid.conf && \
    echo "http_access allow all" >> /etc/squid/squid.conf
# Set permissions for the Squid cache and SSL certificate directories       
# Note: Uncomment the following line if you want to change ownership of the directories
RUN chown -R proxy:proxy /etc/squid/ssl_cert /var/spool/squid


CMD ["squid", "-N", "-f", "/etc/squid/squid.conf"]