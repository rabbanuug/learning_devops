#!/bin/bash

# Email details
SENDER_EMAIL="mimranulmap@gmail.com"
RECEIVER_EMAILs=(
    "mimranulmap+sites_status@gmail.com"
    "mimranulmap11+sites_status@gmail.com"
    "ahadm3016+sites_status@gmail.com"
)
SUBJECT_PREFIX="Website Status"

# List of websites to monitor
websites=(
    "https://www.imranulislam.org"
    "https://www.imranslab.org"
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
    # Debugging: Print the email details before sending
    echo "Sending email with subject: $subject"
    echo -e "Subject:$subject\n\n$body" | ssmtp $RECEIVER_EMAILS 2>&1 | tee -a $LOG_FILE
    if [ $? -eq 0 ]; then
        echo "Email sent successfully" >> $LOG_FILE
    else
        echo "Failed to send email" >> $LOG_FILE
    fi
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
        current_status=$(check_website_status $website)

        # Debugging: Print the website status change
        log_message "Checking website $website: $current_status"

        if [ "${previous_status[$website]}" != "$current_status" ]; then
            if [ "$current_status" == "DOWN" ]; then
                send_email "$SUBJECT_PREFIX - $website is DOWN" "The website $website is currently down."
                log_message "Website $website is DOWN, email sent."
            else
                send_email "$SUBJECT_PREFIX - $website is UP" "The website $website is back online."
                log_message "Website $website is UP, email sent."
            fi
            previous_status["$website"]=$current_status
        fi
    done
    sleep 1  # Check every second
done
