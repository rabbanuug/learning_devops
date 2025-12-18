#!/bin/bash

# Email details
SENDER_EMAIL="mimranulmap@gmail.com"
RECEIVER_EMAILS=(
    "mimranulmap@gmail.com"
    "mimranulmap11@gmail.com"
    "ahadm3016@gmail.com"
)
SUBJECT_PREFIX="Website Status"

# List of websites to monitor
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
)

# Log file path
LOG_FILE="./app/monitor_log.txt"

# Function to send email using ssmtp
send_email() {
    subject=$1
    body=$2
    echo "Sending email with subject: $subject"
    
    for email in "${RECEIVER_EMAILS[@]}"; do
        echo -e "Subject:$subject\n\n$body" | ssmtp "$email" 2>&1 | tee -a $LOG_FILE
        if [ $? -eq 0 ]; then
            echo "$(date) - Email sent successfully to $email" >> $LOG_FILE
        else
            echo "$(date) - Failed to send email to $email" >> $LOG_FILE
        fi
    done
}

# Function to check if website is online
check_website_status() {
    local website=$1
    http_status=$(curl -o /dev/null -s -w "%{http_code}" $website)

    if [ "$http_status" -eq 200 ]; then
        echo "UP"
    else
        echo "DOWN"
    fi
}

# Main loop to monitor websites
declare -A previous_status

# Initialize status to DOWN
for website in "${websites[@]}"; do
    previous_status["$website"]="DOWN"
done

# Start logging
log_message() {
    echo "$(date) - $1" >> $LOG_FILE
}

while true; do
    for website in "${websites[@]}"; do
    current_status=$(check_website_status "$website")
    clean_url=$(echo "$website" | sed -E 's|https://([^/]*).*$|\1|')

    log_message "Checking website ${clean_url}: $current_status"

    if [ "${previous_status[$website]}" != "$current_status" ]; then
        if [ "$current_status" == "DOWN" ]; then
            send_email "$SUBJECT_PREFIX - $clean_url is DOWN" "The website $website is currently down."
            log_message "Website $clean_url is DOWN, email sent."
        else
            send_email "$SUBJECT_PREFIX - $clean_url is UP" "The website $website is back online."
            log_message "Website $clean_url is UP, email sent."
        fi
        previous_status["$website"]=$current_status
    fi
    done
    sleep 1 # Check every second
done