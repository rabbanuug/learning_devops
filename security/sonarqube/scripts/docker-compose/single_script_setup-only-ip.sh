#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Error handling
trap 'cleanup_on_error' ERR

cleanup_on_error() {
    echo -e "${RED}[ERROR] Deployment failed. Cleaning up...${NC}"
    # docker compose down -v 2>/dev/null || true
    echo -e "${YELLOW}[DEBUG] Cleanup skipped to allow log inspection.${NC}"
    exit 1
}

print_info() {
    echo -e "${GREEN}[INFO] $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}[WARN] $1${NC}"
}

print_error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

# Usage information
usage() {
    cat <<EOF
Usage: $0 <db_username> <db_password> [retention_days] [data_path] [server_ip]

Arguments:
  db_username      Database username (required)
  db_password      Database password (required, min 12 chars)
  retention_days   Backup retention in days (optional, default: 7)
  data_path        Data storage path (optional, default: ./data)
  server_ip        Server IP address (optional, auto-detected if not provided)

Example:
  $0 sonarqube 'MyStr0ng!P@ssw0rd' 7 ./data 192.168.1.100
  $0 sonarqube 'MyStr0ng!P@ssw0rd'  # Auto-detect IP

EOF
    exit 1
}

# Validate inputs
if [ $# -lt 2 ]; then
    print_error "Insufficient arguments"
    usage
fi

DB_USERNAME=$1
DB_PASSWORD=$2
RETENTION_DAYS=${3:-7}
DATA_PATH=${4:-./data}
SERVER_IP=${5:-$(hostname -I | awk '{print $1}')}
EMAIL=${6:-""}

# Validate password strength
if [ ${#DB_PASSWORD} -lt 12 ]; then
    print_error "Password must be at least 12 characters"
    exit 1
fi

# Check prerequisites
print_info "Checking prerequisites..."

if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

if ! docker compose version &> /dev/null; then
    print_error "Docker Compose is not installed or not available."
    exit 1
fi

# Check disk space (minimum 10GB recommended)
AVAILABLE=$(df -BG . | tail -1 | awk '{print $4}' | sed 's/G//')
if [ "$AVAILABLE" -lt 10 ]; then
    print_warning "Less than 10GB available disk space. SonarQube may run out of space."
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

print_info "All prerequisites met"

# Configure system parameters
print_info "Configuring system parameters..."
sudo sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf > /dev/null
sudo sysctl -w fs.file-max=65536
echo "fs.file-max=65536" | sudo tee -a /etc/sysctl.conf > /dev/null

# Create directory structure
print_info "Creating directory structure..."
mkdir -p ${DATA_PATH}/{sonarqube_{data,extensions,logs},postgresql_{data,wal}}
mkdir -p backups scripts nginx/{conf.d,certs}

# Set proper permissions
print_info "Setting permissions..."
sudo chown -R 1000:1000 ${DATA_PATH}/sonarqube_*
sudo chown -R 999:999 ${DATA_PATH}/postgresql_*
chmod 755 backups scripts

# Generate docker-compose.yml
print_info "Generating docker-compose.yml..."
cat <<'COMPOSE_EOF' > docker-compose.yml
services:
  sonarqube:
    image: sonarqube:lts-community
    container_name: sonarqube
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      SONAR_JDBC_URL: jdbc:postgresql://db:5432/sonarqube
      SONAR_JDBC_USERNAME: ${SONAR_DB_USERNAME}
      SONAR_JDBC_PASSWORD: ${SONAR_DB_PASSWORD}
      SONAR_WEB_JAVAOPTS: "-Xmx2g -Xms512m -XX:+UseG1GC"
      SONAR_CE_JAVAOPTS: "-Xmx1g -Xms256m -XX:+UseG1GC"
      SONAR_WEB_HTTP_STRICTTRANSPORTSECURITY: "max-age=31536000; includeSubDomains"
      SONAR_WEB_SESSIONTIMEOUTINMINUTES: "15"
      SONAR_ES_BOOTSTRAP_CHECKS_DISABLE: "true"
      SONAR_SEARCH_JAVAADDITIONALOPTS: "-Dbootstrap.system_call_filter=false"
    volumes:
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_logs:/opt/sonarqube/logs
      - sonarqube_temp:/opt/sonarqube/temp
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
    read_only: true
    read_only: true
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
      POSTGRES_HOST_AUTH_METHOD: scram-sha-256
    volumes:
      - postgresql_data:/var/lib/postgresql/data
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
  sonarqube_temp:
    driver: local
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
COMPOSE_EOF

# Generate .env file
print_info "Generating .env file..."
cat <<ENV_EOF > .env
SONAR_DB_USERNAME=${DB_USERNAME}
SONAR_DB_PASSWORD=${DB_PASSWORD}
BACKUP_RETENTION_DAYS=${RETENTION_DAYS}
DATA_PATH=${DATA_PATH}
ENV_EOF

# Generate nginx main config
print_info "Generating nginx configuration..."
cat <<'NGINX_MAIN_EOF' > ./nginx/nginx.conf
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log warn;
pid /var/run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';
    
    access_log /var/log/nginx/access.log main;
    
    sendfile on;
    tcp_nopush on;
    keepalive_timeout 65;
    
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;
    
    include /etc/nginx/conf.d/*.conf;
}
NGINX_MAIN_EOF

# Generate nginx site config
cat <<NGINX_SITE_EOF > ./nginx/conf.d/sonarqube.conf
limit_req_zone \$binary_remote_addr zone=sonar_limit:10m rate=10r/s;

upstream sonarqube {
    server sonarqube:9000;
    keepalive 32;
}

# HTTP server (no redirect since using IP)
server {
    listen 80;
    server_name ${SERVER_IP} localhost _;

    # Security Headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Rate limiting
    limit_req zone=sonar_limit burst=20 nodelay;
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
        
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Connection "";
        
        # WebSocket support
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        
        # Buffer settings
        proxy_buffering off;
        proxy_request_buffering off;
    }
}

# Optional HTTPS server (if you add SSL cert later)
# server {
#     listen 443 ssl http2;
#     server_name ${SERVER_IP};
#
#     ssl_certificate /etc/nginx/certs/fullchain.pem;
#     ssl_certificate_key /etc/nginx/certs/privkey.pem;
#     ssl_protocols TLSv1.2 TLSv1.3;
#     ssl_ciphers 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384';
#     ssl_prefer_server_ciphers off;
#
#     add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
#     add_header X-Frame-Options "SAMEORIGIN" always;
#     add_header X-Content-Type-Options "nosniff" always;
#     add_header X-XSS-Protection "1; mode=block" always;
#
#     limit_req zone=sonar_limit burst=20 nodelay;
#     client_max_body_size 50M;
#
#     location /health {
#         access_log off;
#         return 200 "healthy\n";
#         add_header Content-Type text/plain;
#     }
#
#     location / {
#         proxy_pass http://sonarqube;
#         proxy_http_version 1.1;
#         proxy_set_header Host \$host;
#         proxy_set_header X-Real-IP \$remote_addr;
#         proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
#         proxy_set_header X-Forwarded-Proto \$scheme;
#         proxy_buffering off;
#     }
# }
NGINX_SITE_EOF

# Generate backup script
print_info "Generating backup script..."
cat <<'BACKUP_EOF' > ./scripts/backup.sh
#!/bin/sh
set -e

BACKUP_DIR="/backups"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-7}"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/sonarqube_${DATE}.sql.gz"

echo "[$(date)] Starting backup..."
mkdir -p "${BACKUP_DIR}"

pg_dump -h db -U "${PGUSER}" "${PGDATABASE}" | gzip > "${BACKUP_FILE}"

if [ $? -eq 0 ]; then
    echo "[$(date)] Backup completed: ${BACKUP_FILE}"
    BACKUP_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)
    echo "[$(date)] Backup size: ${BACKUP_SIZE}"
    
    find "${BACKUP_DIR}" -name "sonarqube_*.sql.gz" -type f -mtime +${RETENTION_DAYS} -delete
    echo "[$(date)] Removed backups older than ${RETENTION_DAYS} days"
    
    echo "[$(date)] Current backups:"
    ls -lh "${BACKUP_DIR}"
else
    echo "[$(date)] Backup failed!"
    exit 1
fi

sleep 86400
exec "$0"
BACKUP_EOF

chmod +x ./scripts/backup.sh

# Handle SSL certificates
# print_info "SSL certificates not needed for IP-based deployment"
# print_info "Creating placeholder certificates (nginx requirement)..."

# # Create minimal self-signed cert just to satisfy nginx config (for future HTTPS use)
# openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
#     -keyout ./certs/privkey.pem \
#     -out ./certs/fullchain.pem \
#     -subj "/C=US/ST=State/L=City/O=Organization/CN=${SERVER_IP}" 2>/dev/null

# print_info "Placeholder certificates created (for future HTTPS use)"

# Start services
print_info "Starting services..."
docker compose up -d

# Wait and verify
print_info "Waiting for services to start (this may take 2-3 minutes)..."
sleep 30

# Check service health
print_info "Checking service health..."
for i in {1..12}; do
    if docker compose ps | grep -q "unhealthy"; then
        if [ $i -eq 12 ]; then
            print_error "Some services are still unhealthy after 2 minutes"
            docker compose ps
            print_info "Check logs with: docker compose logs -f"
            exit 1
        fi
        print_warning "Services still starting... (attempt $i/12)"
        sleep 10
    else
        break
    fi
done

# Final status
print_info "Deployment complete!"
echo ""
echo "============================================"
echo "  SonarQube Deployment Summary"
echo "============================================"
echo "HTTP URL:       http://${SERVER_IP}"
echo "Default Login:  admin / admin"
echo ""
echo "⚠️  IMPORTANT SECURITY STEPS:"
echo "1. Change admin password immediately"
echo "2. Enable force authentication"
echo "3. Configure user permissions"
echo "4. Configure firewall to restrict access"
echo ""
echo "⚠️  SECURITY WARNING:"
echo "   Running on HTTP (not HTTPS)"
echo "   Credentials sent in plain text!"
echo "   Only use on trusted networks"
echo ""
echo "To enable HTTPS in the future:"
echo "1. Uncomment HTTPS server block in nginx/conf.d/sonarqube.conf"
echo "2. Generate proper SSL certificate"
echo "3. Restart nginx: docker compose restart nginx"
echo ""
echo "Useful Commands:"
echo "  View logs:     docker compose logs -f"
echo "  Stop services: docker compose stop"
echo "  Start services: docker compose start"
echo "  Full restart:  docker compose restart"
echo "  View status:   docker compose ps"
echo ""
echo "Backup Location: ./backups/"
echo "Retention:       ${RETENTION_DAYS} days"
echo "============================================"