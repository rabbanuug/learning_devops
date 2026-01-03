cat > Dockerfile <<'EOF'
FROM python:3.11-slim-bookworm

# ------------------------------------------------
# 1️⃣ Configure apt to use apt-cacher-ng (BUILD TIME)
# ------------------------------------------------
RUN echo 'Acquire::http::Proxy "http://192.168.1.176:3142";' \
    > /etc/apt/apt.conf.d/01proxy

# ------------------------------------------------
# 2️⃣ System deps (cached by apt-cacher-ng)
# ------------------------------------------------
RUN apt-get update && apt-get install -y \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# ------------------------------------------------
# 3️⃣ Python dependencies
# ------------------------------------------------
RUN pip install --no-cache-dir \
    devpi-server==6.17.0 \
    devpi-web==5.0.1

# ------------------------------------------------
# 4️⃣ Runtime setup
# ------------------------------------------------
RUN useradd --create-home --shell /bin/bash devpi_user

ENV DEVPISERVER_SERVERDIR=/data/server
RUN mkdir -p /data/server && chown -R devpi_user:devpi_user /data

USER devpi_user
WORKDIR /home/devpi_user

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 3141
ENTRYPOINT ["/entrypoint.sh"]
EOF

cat > entrypoint.sh <<'EOF'
#!/bin/sh
set -e

if [ ! -f "$DEVPISERVER_SERVERDIR/.nodeinfo" ]; then
  echo "🔧 Initializing devpi server..."
  devpi-init --serverdir "$DEVPISERVER_SERVERDIR"
fi

exec devpi-server \
  --serverdir "$DEVPISERVER_SERVERDIR" \
  --host 0.0.0.0 \
  --port 3141
EOF

cat > compose.yml <<'EOF'
services:
  devpi:
    build: .
    image: devpi-custom:latest
    container_name: devpi-cache
    ports:
      - "3141:3141"
    environment:
      DEVPISERVER_SERVERDIR: /data/server
    volumes:
      - devpi_data:/data/server
    restart: unless-stopped

volumes:
  devpi_data:
EOF

sudo docker compose up -d --build
