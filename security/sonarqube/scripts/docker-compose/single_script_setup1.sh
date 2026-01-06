#!/bin/bash
cat <<'EOF' > docker-compose.yml
services:
  sonarqube:
    image: sonarqube:lts-community
    container_name: sonarqube
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      # Database configuration
      SONAR_JDBC_URL: jdbc:postgresql://db:5432/sonarqube
      SONAR_JDBC_USERNAME: ${SONAR_DB_USERNAME}
      SONAR_JDBC_PASSWORD: ${SONAR_DB_PASSWORD}
      
      # JVM tuning for production
      SONAR_WEB_JAVAOPTS: "-Xmx2g -Xms512m -XX:+UseG1GC"
      SONAR_CE_JAVAOPTS: "-Xmx1g -Xms256m -XX:+UseG1GC"
      
      # Security headers (additional layer)
      SONAR_WEB_HTTP_STRICTTRANSPORTSECURITY: "max-age=31536000; includeSubDomains"
      
      # Session timeout (15 minutes)
      SONAR_WEB_SESSIONTIMEOUTINMINUTES: "15"
    
    volumes:
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_logs:/opt/sonarqube/logs
    
    # Don't expose directly - use nginx proxy
    expose:
      - "9000"
    
    networks:
      - sonarnet
    
    ulimits:
      nofile:
        soft: 65536
        hard: 65536
      nproc:
        soft: 4096
        hard: 4096
    
    user: "1000:1000"
    
    security_opt:
      - no-new-privileges:true
    
    # Read-only root filesystem (except specific paths)
    read_only: true
    tmpfs:
      - /tmp
      - /opt/sonarqube/temp
    
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 4G
        reservations:
          cpus: '1'
          memory: 2G
    
    healthcheck:
      test: ["CMD-SHELL", "wget --no-verbose --tries=1 --spider http://localhost:9000/api/system/status || exit 1"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 120s
    
    logging:
      driver: "json-file"
      options:
        max-size: "50m"
        max-file: "5"
    
    labels:
      com.example.description: "SonarQube Code Quality Platform"
      com.example.version: "lts-community"

  nginx:
    image: nginx:alpine
    container_name: nginx-proxy
    restart: unless-stopped
    
    ports:
      - "443:443"
      - "80:80"
    
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/conf.d:/etc/nginx/conf.d:ro
      - ./certs:/etc/nginx/certs:ro
      - nginx_cache:/var/cache/nginx
    
    depends_on:
      sonarqube:
        condition: service_healthy
    
    networks:
      - sonarnet
    
    security_opt:
      - no-new-privileges:true
    
    read_only: true
    tmpfs:
      - /var/run
      - /var/cache/nginx
      - /var/log/nginx
    
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 256M
    
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/health"]
      interval: 30s
      timeout: 5s
      retries: 3
    
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  db:
    image: postgres:15-alpine
    container_name: sonarqube-db
    restart: unless-stopped
    
    environment:
      POSTGRES_USER: ${SONAR_DB_USERNAME}
      POSTGRES_PASSWORD: ${SONAR_DB_PASSWORD}
      POSTGRES_DB: sonarqube
      POSTGRES_INITDB_ARGS: "--encoding=UTF8 --lc-collate=C --lc-ctype=C"
      
      # Additional security
      POSTGRES_HOST_AUTH_METHOD: scram-sha-256
      POSTGRES_INITDB_WALDIR: /var/lib/postgresql/wal
    
    volumes:
      - postgresql_data:/var/lib/postgresql/data
      - postgresql_wal:/var/lib/postgresql/wal
    
    # Not exposed to host - only accessible via docker network
    expose:
      - "5432"
    
    networks:
      - sonarnet
    
    user: postgres
    
    security_opt:
      - no-new-privileges:true
    
    deploy:
      resources:
        limits:
          cpus: '1'
          memory: 2G
        reservations:
          cpus: '0.5'
          memory: 1G
    
    command: >
      postgres
      -c max_connections=300
      -c shared_buffers=256MB
      -c effective_cache_size=1GB
      -c maintenance_work_mem=128MB
      -c checkpoint_completion_target=0.9
      -c wal_buffers=16MB
      -c default_statistics_target=100
      -c random_page_cost=1.1
      -c effective_io_concurrency=200
      -c work_mem=2MB
      -c min_wal_size=1GB
      -c max_wal_size=4GB
      -c max_worker_processes=4
      -c max_parallel_workers_per_gather=2
      -c max_parallel_workers=4
      -c logging_collector=on
      -c log_destination=stderr
      -c log_min_duration_statement=1000
    
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${SONAR_DB_USERNAME} -d sonarqube"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  # Database backup service
  db-backup:
    image: postgres:15-alpine
    container_name: sonarqube-backup
    restart: unless-stopped
    
    depends_on:
      db:
        condition: service_healthy
    
    environment:
      PGHOST: db
      PGUSER: ${SONAR_DB_USERNAME}
      PGPASSWORD: ${SONAR_DB_PASSWORD}
      PGDATABASE: sonarqube
      BACKUP_RETENTION_DAYS: ${BACKUP_RETENTION_DAYS:-7}
    
    volumes:
      - ./backups:/backups
      - ./scripts/backup.sh:/backup.sh:ro
    
    networks:
      - sonarnet
    
    security_opt:
      - no-new-privileges:true
    
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
    
    command: sh -c "chmod +x /backup.sh && /backup.sh"
    
    logging:
      driver: "json-file"
      options:
        max-size: "5m"
        max-file: "2"

volumes:
  sonarqube_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH:-./data}/sonarqube_data
  
  sonarqube_extensions:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH:-./data}/sonarqube_extensions
  
  sonarqube_logs:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH:-./data}/sonarqube_logs
  
  postgresql_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH:-./data}/postgresql_data
  
  postgresql_wal:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH:-./data}/postgresql_wal
  
  nginx_cache:
    driver: local

networks:
  sonarnet:
    driver: bridge
    ipam:
      config:
        - subnet: 172.25.0.0/24
    driver_opts:
      com.docker.network.bridge.name: br-sonarqube

EOF

sudo sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf

sudo sysctl -w fs.file-max=65536

mkdir -p data/{sonarqube_{data,extensions,logs},postgresql_{data,wal}} backups scripts nginx/{conf.d,certs}
sudo chown -R 1000:1000 data/sonarqube_*
sudo chown -R 999:999 data/postgresql_*


# nginx configuration
cat <<'EOF' > ./nginx/conf.d/sonarqube.conf
# Rate limiting zone
limit_req_zone $binary_remote_addr zone=sonar_limit:10m rate=10r/s;

# SSL/TLS upstream
upstream sonarqube {
    server sonarqube:9000;
    keepalive 32;
}

# Redirect HTTP to HTTPS
server {
    listen 80;
    server_name your-domain.com;
    return 301 https://$server_name$request_uri;
}

# HTTPS server
server {
    listen 443 ssl http2;
    server_name your-domain.com;

    # SSL Configuration
    ssl_certificate /etc/nginx/certs/fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384';
    ssl_prefer_server_ciphers off;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    # Security Headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Rate limiting
    limit_req zone=sonar_limit burst=20 nodelay;

    # Client body size (for large file uploads)
    client_max_body_size 50M;

    # Timeouts
    proxy_connect_timeout 60s;
    proxy_send_timeout 300s;
    proxy_read_timeout 300s;

    # Health check endpoint
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }

    # SonarQube proxy
    location / {
        proxy_pass http://sonarqube;
        proxy_http_version 1.1;
        
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Connection "";
        
        # WebSocket support
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        
        # Buffer settings
        proxy_buffering off;
        proxy_request_buffering off;
    }
}
EOF

# backup script

cat <<'EOF' > ./scripts/backup.sh
#!/bin/sh
set -e

BACKUP_DIR="/backups"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-7}"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/sonarqube_${DATE}.sql.gz"

echo "[$(date)] Starting backup..."

# Create backup directory if it doesn't exist
mkdir -p "${BACKUP_DIR}"

# Perform backup
pg_dump -h db -U "${PGUSER}" "${PGDATABASE}" | gzip > "${BACKUP_FILE}"

if [ $? -eq 0 ]; then
    echo "[$(date)] Backup completed: ${BACKUP_FILE}"
    
    # Calculate backup size
    BACKUP_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)
    echo "[$(date)] Backup size: ${BACKUP_SIZE}"
    
    # Remove old backups
    find "${BACKUP_DIR}" -name "sonarqube_*.sql.gz" -type f -mtime +${RETENTION_DAYS} -delete
    echo "[$(date)] Removed backups older than ${RETENTION_DAYS} days"
    
    # List current backups
    echo "[$(date)] Current backups:"
    ls -lh "${BACKUP_DIR}"
else
    echo "[$(date)] Backup failed!"
    exit 1
fi

# Wait for 24 hours before next backup
sleep 86400

# Run in loop
exec "$0"
EOF

cat <<EOF > .env
SONAR_DB_USERNAME=$1
SONAR_DB_PASSWORD=$2
BACKUP_RETENTION_DAYS=$3
DATA_PATH=$4
EOF