sudo apt update
sudo apt install mailutils ssmtp  -y

Edit /etc/ssmtp/ssmtp.conf:


root@grafana:/etc/ssmtp# cat ssmtp.conf 
root=mimranulmap@gmail.com
mailhub=smtp.gmail.com:587

AuthUser=mimranulmap@gmail.com
AuthPass=WDKNYEVGHHSDLLZR

UseTLS=YES
UseSTARTTLS=YES
TLS_CA_File=/etc/ssl/certs/ca-certificates.crt

FromLineOverride=YES



root@grafana:/etc/ssmtp# cat revaliases 
# sSMTP aliases
# 
# Format:       local_account:outgoing_address:mailhub
#
# Example: root:your_login@your.domain:mailhub.your.domain[:port]
# where [:port] is an optional port number that defaults to 25.

# Format: local_account:outbound_address:smtp_server:port
root:mimranulmap@gmail.com:smtp.gmail.com:587
grafana:mimranulmap@gmail.com:smtp.gmail.com:587




ssmtp -v rabbanug@gmail.com <<EOF
To:    rabbanug@gmail.com
Subject: ssmtp test
If you see “235 2.7.0 Accepted” and “250 2.0.0 OK”, you’re good!
EOF

ssmtp -v ahadm3016@gmail.com <<EOF
To:    ahadm3016@gmail.com
Subject: ssmtp test
If you see “235 2.7.0 Accepted” and “250 2.0.0 OK”, you’re good!
EOF

ssmtp -v mimranulmap@gmail.com <<EOF
To:    mimranulmap@gmail.com
Subject: ssmtp test
If you see “235 2.7.0 Accepted” and “250 2.0.0 OK”, you’re good!
EOF

ahadh7904@gmail.com

ssmtp -v ahadh7904@gmail.com <<EOF
To:    ahadh7904@gmail.com
Subject: ssmtp test
If you see “235 2.7.0 Accepted” and “250 2.0.0 OK”, you’re good!
EOF