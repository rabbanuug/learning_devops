# docker client setup
# https://www.youtube.com/watch?v=1P1qDFpti38&ab_channel=cbttjm

# quick start---
docker run -d --name devpi \
    --publish 3141:3141 \
    --volume /srv/docker/devpi:/data \
    --env=DEVPI_PASSWORD=changemetoyourlongsecret \
    --restart always \
    muccg/docker-devpi
---

mkdir -p devpi_server
cd devpi_server

---
cat > compose.yml <<'EOF'
services:
  devpi:
    image: muccg/devpi
    container_name: devpi
    restart: always
    ports:
      - "3141:3141"
    volumes:
      - devpi_data:/data
    environment:
      - DEVPI_PASSWORD=1234

volumes:
  devpi_data:
EOF
---

sudo docker compose up -d

---
# create a pip.conf file inside venv (./venv/pip.conf) in client machine.
python3 -m venv venv
cat > venv/pip.conf <<'EOF'
[global]
index-url=http://localhost:3141/root/pypi/+simple
EOF
. venv/bin/activate


# using ip
python3 -m venv venv
cat > venv/pip.conf <<'EOF'
[global]
index-url=http://192.168.1.176:3141/root/pypi/+simple
EOF
. venv/bin/activate

# Now install any packages
---

# Install netcat for ip route
RUN apt-get update \
 && apt-get install -y netcat \
 && rm -rf /var/lib/apt/lists/*

 # Use an optional pip cache to speed development
RUN export HOST_IP=$(ip route| awk '/^default/ {print $3}') \
 && mkdir -p ~/.pip \
 && echo [global] >> ~/.pip/pip.conf \
 && echo extra-index-url = http://$HOST_IP:3141/app/dev/+simple >> ~/.pip/pip.conf \
 && echo [install] >> ~/.pip/pip.conf \
 && echo trusted-host = $HOST_IP >> ~/.pip/pip.conf \
 && cat ~/.pip/pip.conf


# uploading python packages file
pip wheel --download=packages --wheel-dir=wheelhouse -r requirements.txt
pip install "devpi-client>=2.3.0" \
&& export HOST_IP=$(ip route| awk '/^default/ {print $3}') \
&& if devpi use http://$HOST_IP:3141>/dev/null; then \
       devpi use http://$HOST_IP:3141/root/public --set-cfg \
    && devpi login root --password=$DEVPI_PASSWORD  \
    && devpi upload --from-dir --formats=* ./wheelhouse ./packages; \
else \
    echo "No started devpi container found at http://$HOST_IP:3141"; \
fi
