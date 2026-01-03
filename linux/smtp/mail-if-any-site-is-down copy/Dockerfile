FROM python:3.9-slim

# Install necessary packages
RUN apt-get update && apt-get install -y \
    mailutils \
    ssmtp \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory in the container
WORKDIR /app

# Copy the Python script to the container
COPY monitor_sites.py .

# Install Python packages
RUN pip install requests

# Run the script when the container starts
CMD ["python", "monitor_sites.py"]
