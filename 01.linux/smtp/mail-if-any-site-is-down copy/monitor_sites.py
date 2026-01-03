import os
import requests
from time import sleep
from subprocess import Popen, PIPE

# Get environment variables
sender_email = os.getenv("SENDER_EMAIL")
receiver_email = os.getenv("RECEIVER_EMAIL")
password = os.getenv("EMAIL_PASSWORD")

# List of websites to monitor
websites = [
    "https://www.imranulislam.org",
    "https://www.imranslab.org",
    "https://team.imranslab.org",
    "https://imranslab-team.imranslab.org",
    "https://education.imranslab.org",
    "https://imranslab-edu.imranslab.org",
    "https://sr-cleaning.imranslab.org",
    "https://soft-tech.imranslab.org",
    "https://jenkins.imranslab.org",
    "https://grafana.imranslab.org",
    "https://prometheus.imranslab.org",
    "https://kibana.imranslab.org",
    "https://vm.imranslab.org"
]

# Function to send email using ssmtp
def send_email(subject, body):
    try:
        # Prepare email content
        email_content = f"Subject: {subject}\n\n{body}"

        # Send email via ssmtp using subprocess
        process = Popen(['ssmtp', receiver_email], stdin=PIPE, stdout=PIPE, stderr=PIPE)
        process.communicate(input=email_content.encode('utf-8'))
        print(f"Email sent successfully to {receiver_email}")
    except Exception as e:
        print(f"Error sending email: {e}")

# Function to check if website is online
def check_website_status():
    website_status = {}
    for website in websites:
        try:
            response = requests.get(website)
            if response.status_code == 200:
                website_status[website] = 'UP'
            else:
                website_status[website] = 'DOWN'
        except requests.RequestException:
            website_status[website] = 'DOWN'
    return website_status

# Main loop
previous_status = {website: 'DOWN' for website in websites}
while True:
    current_status = check_website_status()

    for website, status in current_status.items():
        if status != previous_status[website]:
            if status == 'DOWN':
                send_email(f"Website {website} is DOWN", f"The website {website} is currently down.")
            else:
                send_email(f"Website {website} is UP", f"The website {website} is back online.")
            previous_status[website] = status

    sleep(10)  # Check every 10 seconds
