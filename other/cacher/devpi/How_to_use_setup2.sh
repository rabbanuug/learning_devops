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

---
cat > compose.yml <<'EOF'
services:
  devpi:
    # Use the official DevPi server image
    image: devpi/devpi
    
    # Map the container port (3141) to a host port (3141)
    ports:
      - "3141:3141"
      
    # Mount a volume to persist the DevPi cache data
    # This is crucial! It ensures your downloaded packages are saved permanently.
    volumes:
      - devpi_data:/data
      
    # Set the root password (required for initial server setup)
    # !!! CHANGE THIS PASSWORD TO A SECURE VALUE !!!
    environment:
      DEVPI_ROOT_PASSWORD: your-secure-root-password
      
    # Start the server and tell it where to store the data
    command: devpi-server --serverdir /data
    
    # Restart the container automatically on failure
    restart: always

# Define the persistent volume where the cached packages will live
volumes:
  devpi_data:
EOF
---

---
# create a pip.conf file inside venv (./venv/pip.conf) in client machine.
python3 -m venv venv
cat > venv/pip.conf <<'EOF'
[global]
index-url=http://localhost:3141/root/pypi/+simple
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
