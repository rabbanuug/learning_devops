#!/bin/bash

# Email details
SENDER_EMAIL="mimranulmap@gmail.com"
RECEIVER_EMAIL="mimranulmap11@gmail.com"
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
    "https://jenkins.imranslab.org"
    "https://grafana.imranslab.org"
    "https://prometheus.imranslab.org"
    "https://kibana.imranslab.org"
    "https://vm.imranslab.org"
)

# Function to send email using ssmtp
send_email() {
    subject=$1
    body=$2
    # Debugging: Print the email details before sending
    echo "Sending email with subject: $subject"
    echo -e "Subject:$subject\n\n$body" | ssmtp $RECEIVER_EMAIL
    if [ $? -eq 0 ]; then
        echo "Email sent successfully"
    else
        echo "Failed to send email"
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
    echo "$(date) - $1" >> ./app/monitor_log.txt
}

while true; do
    for website in "${websites[@]}"; do
        current_status=$(check_website_status $website)

        # Debugging: Print the website status change
        echo "$(date) - Checking website $website: $current_status" >> ./app/monitor_log.txt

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
