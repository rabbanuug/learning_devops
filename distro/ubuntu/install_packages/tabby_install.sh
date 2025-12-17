#!/bin/bash

# Define GitHub repository (hardcoded)
REPO_NAME="tabby"

# Function to check if software is installed
check_installed() {
    if command -v $1 &> /dev/null; then
        echo "$1 is already installed. No need to reinstall."
        exit 0
    fi
}

# Function to get the latest release details dynamically
get_latest_release() {
    # Fetch the latest release data from GitHub API
    GITHUB_API_URL="https://api.github.com/repos/$REPO_NAME/releases"
    
    # Fetch release data from GitHub API
    LATEST_RELEASE=$(curl -s $GITHUB_API_URL | jq 'map(select(.prerelease == false)) | .[0]')
    
    # Extract release tag and download URL
    LATEST_TAG=$(echo $LATEST_RELEASE | jq -r '.tag_name')
    DEB_URL=$(echo $LATEST_RELEASE | jq -r '.assets[] | select(.name | test(".*-linux-x64\\.deb$")) | .browser_download_url')
    
    echo "Latest Stable Version: $LATEST_TAG"
    echo "Downloading from: $DEB_URL"
    
    # Download the .deb file
    wget $DEB_URL -O "$1-${LATEST_TAG}-linux-x64.deb"
    
    echo "Downloaded: $1-${LATEST_TAG}-linux-x64.deb"
}

# Function to install the .deb package
install_deb() {
    # Arguments: $1 - Software name, $2 - Downloaded .deb file
    echo "Installing $1..."
    sudo dpkg -i "$2"
    echo "Fixing missing dependencies..."
    sudo apt -f install
    rm "$2"
    echo "$1 installation completed successfully!"
}

# Main Script Execution

# Ask user for software name (case-insensitive)
read -p "Enter the software name (e.g., Tabby, tabby): " SOFTWARE_NAME

# Convert the software name to lowercase (for consistency)
SOFTWARE_NAME=$(echo "$SOFTWARE_NAME" | tr '[:upper:]' '[:lower:]')

# Check if software is already installed
check_installed "$SOFTWARE_NAME"

# Get the latest release details
get_latest_release "$SOFTWARE_NAME"

# Install the downloaded .deb file
install_deb "$SOFTWARE_NAME" "$SOFTWARE_NAME-${LATEST_TAG}-linux-x64.deb"
