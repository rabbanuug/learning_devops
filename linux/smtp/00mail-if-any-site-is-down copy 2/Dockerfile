FROM ubuntu:20.04

# Install necessary packages
RUN apt-get update && apt-get install -y \
    mailutils \
    ssmtp \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory in the container
WORKDIR /app

# Copy the Bash script to the container
COPY monitor_sites.sh .

# Make the Bash script executable
RUN chmod +x monitor_sites.sh

# Run the script when the container starts
CMD ["./monitor_sites.sh"]
