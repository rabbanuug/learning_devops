DEPLOYMENT CHECKLIST:

1. System Requirements:
   - vm.max_map_count >= 262144
     sudo sysctl -w vm.max_map_count=262144
     echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
   - fs.file-max >= 65536
     sudo sysctl -w fs.file-max=65536
2. Create required directories:
   mkdir -p data/{sonarqube_{data,extensions,logs},postgresql_{data,wal}} backups scripts nginx/{conf.d,certs}
   sudo chown -R 1000:1000 data/sonarqube_*
   sudo chown -R 999:999 data/postgresql_*
3. Create .env file with:
   SONAR_DB_USERNAME=sonarqube
   SONAR_DB_PASSWORD=<strong-password-here>
   BACKUP_RETENTION_DAYS=7
   DATA_PATH=./data
4. Generate SSL certificates (use Let's Encrypt or self-signed):
   See nginx/README.md for certificate setup
5. Configure nginx (see nginx/conf.d/sonarqube.conf.example)
6. Create backup script (scripts/backup.sh):
   See scripts/backup.sh.example
7. Security hardening:
   - Change default SonarQube admin password immediately after first login
   - Enable force authentication
   - Configure LDAP/SAML if available
   - Set up webhook security tokens
   - Review and configure project visibility
8. Monitoring setup:
   - Configure external monitoring (Prometheus/Grafana)
   - Set up log aggregation
   - Configure alerting rules
9. Start services:
   docker compose up -d
10. Post-deployment:
    - Verify health: docker compose ps
    - Check logs: docker compose logs -f
    - Access: https://your-domain.com
    - Default credentials: admin/admin (CHANGE IMMEDIATELY)