# Use an official Alpine image
FROM alpine:latest

# Install Git and Git daemon
RUN apk update && apk add git git-daemon

# Create a directory for Git repositories
RUN mkdir -p /srv/git-cache

# Set the working directory
WORKDIR /srv/git-cache

# Expose the necessary port for Git daemon
EXPOSE 9418

# Command to start the Git daemon and expose repositories
CMD ["git", "daemon", "--base-path=/srv/git-cache", "--export-all", "--reuseaddr", "--verbose", "--listen=0.0.0.0"]
