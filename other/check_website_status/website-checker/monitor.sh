#!/bin/sh
EXPORT_FILE="/textfile_collector/web_status.prom"

websites="https://www.imranslab.org https://www.imranulislam.org https://team.imranslab.org https://imranslab-team.imranslab.org https://education.imranslab.org https://imranslab-edu.imranslab.org https://sr-cleaning.imranslab.org https://soft-tech.imranslab.org https://jenkins.imranslab.org/login?from=%2F https://grafana.imranslab.org/login https://prometheus.imranslab.org/graph https://kibana.imranslab.org https://vm.imranslab.org https://pokemon.imranslab.org https://pikachu.imranslab.org https://charmander.imranslab.org"

echo "# HELP website_up Website availability (1 = UP, 0 = DOWN)" > "$EXPORT_FILE"
echo "# TYPE website_up gauge" >> "$EXPORT_FILE"

check_website() {
    website="$1"
    status=$(curl -o /dev/null -s -w "%{http_code}" "$website")
    clean_url=$(echo "$website" | cut -d/ -f3)

    if [ "$status" -eq 200 ]; then
        echo "website_up{site=\"$clean_url\"} 1"
    else
        echo "website_up{site=\"$clean_url\"} 0"
    fi
}

for website in $websites; do
    check_website "$website" >> "$EXPORT_FILE" &
done