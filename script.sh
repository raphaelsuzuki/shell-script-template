#!/bin/bash

# Project: [Project Title]
# Description: [Brief description of the script's purpose]
# Author: [Your Name/Organization]
# License: MIT

# --- Configuration Variables (Default Values) ---
# These can be overridden by a configuration file or command-line arguments.
LOG_DIR="/var/log/$(basename "$0" .sh)"
NOTIFY_EMAIL=""
CONFIG_FILE=""

# --- Functions ---

# Function to display usage information
usage() {
    echo "Usage: $(basename "$0") [OPTIONS]"
    echo "[Brief description of script functionality]"
    echo ""
    echo "Options:"
    echo "  -c, --config FILE   Specify a custom configuration file."
    echo "  -h, --help          Display this help message."
    echo "  -v, --version       Display script version."
    echo ""
    exit 0
}

# Function for logging messages
log() {
    local level="INFO"
    local message="$@"
    if [[ "$1" =~ ^(INFO|WARN|ERROR|DEBUG)$ ]]; then
        level="$1"
        shift
        message="$@"
    fi
    mkdir -p "$LOG_DIR"
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$$] [$level] $message" | tee -a "$LOG_DIR/$(basename "$0" .sh).log"
    if [[ "$level" == "ERROR" && -n "$NOTIFY_EMAIL" ]]; then
        echo "Error in $(basename "$0"): $message" | mail -s "$(basename "$0") Error" "$NOTIFY_EMAIL"
    fi
}

# Function to load configuration
load_config() {
    local config_paths=(
        "$CONFIG_FILE" # User-specified config
        "/etc/$(basename "$0" .sh).conf.example" # System-wide config example
        "$(dirname "$0")/.$(basename "$0" .sh).conf.example" # Script directory config example
    )

    for path in "${config_paths[@]}"; do
        if [[ -f "$path" ]]; then
            log "INFO" "Loading configuration from: $path"
            # Source the config file, allowing it to override defaults
            # shellcheck disable=SC1090
            source "$path"
            return 0
        fi
    done
    log "INFO" "No custom configuration file found, using default values."
    return 1
}

# Function for error handling
handle_error() {
    local last_command="$BASH_COMMAND"
    local exit_code="$1"
    log "ERROR" "Command failed with exit code $exit_code: $last_command"
    exit "$exit_code"
}

# --- Main Script Logic ---

# Set up error trap
trap 'handle_error $?' ERR

# Parse command-line arguments
while [[ "$#" -gt 0 ]]; do
    case "$1" in
        -c|--config)
            CONFIG_FILE="$2"
            shift # past argument
            shift # past value
            ;;
        -h|--help)
            usage
            ;;
        -v|--version)
            echo "$(basename "$0") Version 1.0.0"
            exit 0
            ;;
        -*)
            log "ERROR" "Unknown option: $1"
            usage
            ;;
        *)
            # Positional arguments can be handled here if needed
            shift # past argument
            ;;
    esac
done

# Load configuration
load_config

log "INFO" "Script started."

# --- Your script's core logic goes here ---
# Example: echo "Hello from [Project Title]!"
# Example: Perform some task, e.g., check a service status, process files.

log "INFO" "Script finished successfully."

exit 0
