mkdir -p zabbix-prod
cd zabbix-prod
mkdir -p data-mysql data-zbx


# cat > '.env' <<'EOF'
# MYSQL_ROOT_PASSWORD=SuperSecureRootPass
# MYSQL_DATABASE=zabbix
# MYSQL_USER=zabbix
# MYSQL_PASSWORD=SuperSecureZbxPass
# PHP_TZ=Asia/Dhaka
# ZBX_SERVER_NAME=Zabbix Monitoring
# EOF

cat > compose.yml <<'EOF'
services:
  mysql:
    image: mysql:8.0
    container_name: zbx-mysql
    restart: unless-stopped
    environment:
      MYSQL_DATABASE: zabbix
      MYSQL_USER: zabbix
      MYSQL_PASSWORD: SuperSecureZbxPass
      MYSQL_ROOT_PASSWORD: RootPass123
    volumes:
      - ./mysql_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-u", "root", "--password=RootPass123"]
      interval: 10s
      timeout: 5s
      retries: 5

  zabbix-server:
    image: zabbix/zabbix-server-mysql:alpine-6.0-latest
    container_name: zabbix-server
    restart: unless-stopped
    depends_on:
      mysql:
        condition: service_healthy
    environment:
      DB_SERVER_HOST: zbx-mysql
      MYSQL_DATABASE: zabbix
      MYSQL_USER: zabbix
      MYSQL_PASSWORD: SuperSecureZbxPass
    ports:
      - "10051:10051"
    volumes:
      - ./zabbix_alertscripts:/usr/lib/zabbix/alertscripts
      - ./zabbix_external:/usr/lib/zabbix/externalscripts

  zabbix-web:
    image: zabbix/zabbix-web-nginx-mysql:alpine-6.0-latest
    container_name: zabbix-web
    restart: unless-stopped
    depends_on:
      zabbix-server:
        condition: service_started
    environment:
      DB_SERVER_HOST: zbx-mysql
      MYSQL_DATABASE: zabbix
      MYSQL_USER: zabbix
      MYSQL_PASSWORD: SuperSecureZbxPass
      PHP_TZ: Asia/Dhaka
    ports:
      - "8080:8080"

  zabbix-agent:
    image: zabbix/zabbix-agent:alpine-6.0-latest
    container_name: zabbix-agent
    restart: unless-stopped
    depends_on:
      zabbix-server:
        condition: service_started
    environment:
      ZBX_HOSTNAME: docker-host
      ZBX_SERVER_HOST: zabbix-server
    ports:
      - "10050:10050"

volumes:
  mysql_data:
EOF


sudo docker compose down && sudo docker compose up -d

sudo docker exec zbx-mysql mysqldump -uzabbix -p${MYSQL_PASSWORD} zabbix > backup.sql
