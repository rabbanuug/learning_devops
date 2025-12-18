# https://www.zabbix.com/documentation/current/en/manual/installation/containers

cat > '.env' <<'EOF'
# --- Postgres ---
POSTGRES_USER=zabbix
POSTGRES_PASSWORD=change_this_strong_password
POSTGRES_DB=zabbix

# --- Zabbix ---https://www.zabbix.com/documentation/current/en/manual/installation/containers
ZBX_SERVER_NAME=Zabbix @ ImransLab
ZBX_DEFAULT_TIMEZONE=Asia/Dhaka
EOF

cat > compose.yml <<'EOF'
services:
  db:
    image: postgres:16-alpine
    container_name: zabbix-postgres
    restart: unless-stopped
    environment:
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
    volumes:
      - zbx-pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}"]
      interval: 10s
      timeout: 5s
      retries: 10
    networks: [zbx-net]

  server:
    image: zabbix/zabbix-server-pgsql:alpine-7.0.17
    container_name: zabbix-server
    depends_on:
      db:
        condition: service_healthy
    restart: unless-stopped
    environment:
      DB_SERVER_HOST: db
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
      ZBX_STARTPOLLERS: 10
      ZBX_CACHESIZE: 256M
      ZBX_HISTORYCACHESIZE: 256M
      ZBX_HISTORYINDEXCACHESIZE: 128M
      ZBX_TRENDCACHESIZE: 128M
      ZBX_VALUECACHESIZE: 256M
      ZBX_STARTDISCOVERERS: 5
      ZBX_STARTPINGERS: 5
      ZBX_STARTHTTPPOLLERS: 5
    ports:
      - "10051:10051"         # Zabbix server port
    volumes:
      - zbx-server-externalscripts:/usr/lib/zabbix/externalscripts:rw
      - zbx-server-alertscripts:/usr/lib/zabbix/alertscripts:rw
    networks: [zbx-net]

  web:
    image: zabbix/zabbix-web-nginx-pgsql:alpine-7.0.17
    container_name: zabbix-web
    depends_on:
      - server
    restart: unless-stopped
    environment:
      DB_SERVER_HOST: db
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
      ZBX_SERVER_HOST: server
      ZBX_SERVER_NAME: ${ZBX_SERVER_NAME}
      PHP_TZ: ${ZBX_DEFAULT_TIMEZONE}
    ports:
      - "8080:8080"           # HTTP
      # - "8443:8443"         # HTTPS (enable if you configure TLS inside the container)
    networks: [zbx-net]

  # Optional: an agent inside the same host so Zabbix can monitor the Docker host quickly.
  # For deeper host metrics, consider installing a native agent or mounting /proc,/sys.
  agent:
    image: zabbix/zabbix-agent2:alpine-7.0.17
    container_name: zabbix-agent2
    restart: unless-stopped
    volumes:
      - /:/hostfs:ro
      - /proc:/hostfs/proc:ro
      - /sys:/hostfs/sys:ro
      - /etc/localtime:/etc/localtime:ro
    environment:
      ZBX_HOSTNAME: docker-host
      ZBX_SERVER_HOST: server
      ZBX_CONTAINER_MODE: "1"    
      ZBX_ACTIVE_ALLOW: "true"
    # minimal mounts; add /proc and /sys if you want full host stats from inside container
    networks: [zbx-net]

networks:
  zbx-net:

volumes:
  zbx-pgdata:
  zbx-server-externalscripts:
  zbx-server-alertscripts:
EOF

sudo docker compose pull
sudo docker compose up -d
