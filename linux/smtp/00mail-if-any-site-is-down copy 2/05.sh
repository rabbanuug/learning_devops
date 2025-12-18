#!/bin/bash

SENDER_EMAIL="mimranulmap@gmail.com"
RECEIVER_EMAILS=(
    "mimranulmap@gmail.com"
    "mimranulmap11@gmail.com"
    "ahadm3016@gmail.com"
)
SUBJECT_PREFIX="Website Status"
LOG_FILE="./app/monitor_log.txt"

websites=(
    "https://www.imranslab.org"
    "https://www.imranulislam.org"
    "https://team.imranslab.org"
    "https://imranslab-team.imranslab.org"
    "https://education.imranslab.org"
    "https://imranslab-edu.imranslab.org"
    "https://sr-cleaning.imranslab.org"
    "https://soft-tech.imranslab.org"
    "https://jenkins.imranslab.org/login?from=%2F"
    "https://grafana.imranslab.org/login"
    "https://prometheus.imranslab.org/graph"
    "https://kibana.imranslab.org"
    "https://vm.imranslab.org"
    "https://pokemon.imranslab.org"
    "https://pikachu.imranslab.org"
    "https://charmander.imranslab.org"
)

declare -A previous_status
for website in "${websites[@]}"; do
    previous_status["$website"]="DOWN"
done

log_message() {
    echo "$(date) - $1" >> "$LOG_FILE"
}

send_email() {
    subject=$1
    body=$2
    for email in "${RECEIVER_EMAILS[@]}"; do
        echo -e "Subject:$subject\n\n$body" | ssmtp "$email" >> "$LOG_FILE" 2>&1 &
    done
}

check_single_site() {
    website=$1
    current_status=$(curl -o /dev/null -s -w "%{http_code}" "$website")
    clean_url=$(echo "$website" | sed -E 's|https://([^/]*).*$|\1|')

    if [ "$current_status" -eq 200 ]; then
        echo "$website|$clean_url|UP"
    else
        echo "$website|$clean_url|DOWN"
    fi
}

while true; do
    tmpfile=$(mktemp)
    for website in "${websites[@]}"; do
        check_single_site "$website" >> "$tmpfile" &
    done
    wait  # Wait for all background jobs to finish

    # Build the summary email content
    summary=""
    while IFS="|" read -r website clean_url status; do
        log_message "Checked $clean_url: $status"

        if [ "${previous_status[$website]}" != "$status" ]; then
            previous_status["$website"]=$status
            if [ "$status" == "DOWN" ]; then
                summary+="⚠️ $clean_url is DOWN\n"
            else
                summary+="✅ $clean_url is UP\n"
            fi
        fi
    done < "$tmpfile"
    rm "$tmpfile"

    # If there are updates, send a summary email
    if [ -n "$summary" ]; then
        send_email "$SUBJECT_PREFIX - Status Update" "$summary"
        log_message "Summary email sent:\n$summary"
    fi

    sleep 60  # Wait 1 minute before next check
done
