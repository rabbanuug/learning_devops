# Use Python 3.9 base image
FROM python:3.14-slim

# Set the working directory in the container
WORKDIR /app

# Copy the Python script to the container
COPY monitor_sites.py .

# Install the required Python packages
RUN pip install requests

# Run the script when the container starts
CMD ["python", "monitor_sites.py"]