mkdir -p php-fpm-exporter
cd php-fpm-exporter

cat > Dockerfile <<'EOF'
FROM prometheus-community/php-fpm-exporter:latest

# Expose metrics port
EXPOSE 9253

# Command to run PHP-FPM Exporter
CMD ["php-fpm-exporter", "--phpfpm.scrape-uri=unix:/var/run/php/php8.1-fpm.sock"]
EOF

cat > docker-compose-php-fpm-exporter.yml <<'EOF'
services:
  php-fpm-exporter:
    build: .
    container_name: php-fpm-exporter
    ports:
      - "9253:9253"  # Expose port 9253 for Prometheus to scrape
    volumes:
      - /var/run/php:/var/run/php  # Mount PHP socket for FPM exporter to scrape
    restart: unless-stopped
EOF

sudo docker compose -f docker-compose-php-fpm-exporter.yml down
sudo docker compose -f docker-compose-php-fpm-exporter.yml up -d