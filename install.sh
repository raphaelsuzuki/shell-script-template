#!/bin/bash

# Project: [Project Title] Installer
# Description: Installation script for the [Project Title] shell script.
# Author: [Your Name/Organization]
# License: MIT

# --- Configuration Variables ---
SCRIPT_NAME="script.sh"CONFIG_NAME="script.conf.example".example"
INSTALL_DIR="/usr/local/bin"
CONFIG_INSTALL_DIR="/etc"
LOG_DIR="/var/log/$(basename "$0" .sh)"
NOTIFY_EMAIL=""

# --- Functions ---

# Function for logging messages
log() {
    local level="INFO"
    local message="$@"
    if [[ "$1" =~ ^(INFO|WARN|ERROR|DEBUG)$ ]]; then
        level="$1"
        shift
        message="$@"
    fi
    mkdir -p "$LOG_DIR" 2>/dev/null # Suppress error if dir exists
    echo "$(date "+%Y-%m-%d %H:%M:%S") [$$] [$level] $message" | tee -a "$LOG_DIR/$(basename "$0" .sh).log"
    if [[ "$level" == "ERROR" && -n "$NOTIFY_EMAIL" ]]; then
        echo "Error in $(basename "$0"): $message" | mail -s "$(basename "$0") Error" "$NOTIFY_EMAIL"
    fi
}

# Function for error handling
handle_error() {
    local last_command="$BASH_COMMAND"
    local exit_code="$1"
    log "ERROR" "Installation failed. Command exited with status $exit_code: $last_command"
    exit "$exit_code"
}

# Set up error trap
trap 'handle_error $?' ERR

# --- Main Installation Logic ---

log "INFO" "Starting installation of [Project Title]..."

# Check for root privileges
if [[ "$EUID" -ne 0 ]]; then
    log "ERROR" "This script must be run as root. Please use sudo."
    exit 1
fi

# Copy script to install directory
log "INFO" "Copying $SCRIPT_NAME to $INSTALL_DIR/"
cp "./$SCRIPT_NAME" "$INSTALL_DIR/$(basename "$SCRIPT_NAME")"
chmod +x "$INSTALL_DIR/$(basename "$SCRIPT_NAME")"
chown root:root "$INSTALL_DIR/$(basename "$SCRIPT_NAME")"
log "INFO" "Script installed to $INSTALL_DIR/$(basename "$SCRIPT_NAME")"

# Copy config example to config install directory
log "INFO" "Copying $CONFIG_NAME to $CONFIG_INSTALL_DIR/"
cp "./$CONFIG_NAME" "$CONFIG_INSTALL_DIR/$(basename "$CONFIG_NAME")"
chown root:root "$CONFIG_INSTALL_DIR/$(basename "$CONFIG_NAME")"
log "INFO" "Configuration example installed to $CONFIG_INSTALL_DIR/$(basename "$CONFIG_NAME")"
log "INFO" "Please edit $CONFIG_INSTALL_DIR/$(basename "$CONFIG_NAME") to configure your script."

log "INFO" "Installation complete. You can now run: $(basename "$SCRIPT_NAME")"

exit 0
