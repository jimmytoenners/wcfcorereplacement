#!/bin/bash
# Linux Service Uninstallation Script for WCF Service Replacement
# Run with sudo

set -e  # Exit on any error

SERVICE_NAME="wcf-service-replacement"
SERVICE_USER="wcf-service"
INSTALL_DIR="/opt/wcf-service-replacement"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
LOG_DIR="/var/log/wcf-service-replacement"
DATA_DIR="/var/lib/wcf-service-replacement"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}[REMOVE]${NC} $1"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    print_error "This script must be run as root (use sudo)"
    exit 1
fi

print_header "Uninstalling WCF Service Replacement Linux Service"

# Stop the service if it's running
if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
    print_status "Stopping service..."
    systemctl stop "$SERVICE_NAME"
else
    print_warning "Service is not running"
fi

# Disable the service if it's enabled
if systemctl is-enabled --quiet "$SERVICE_NAME" 2>/dev/null; then
    print_status "Disabling service..."
    systemctl disable "$SERVICE_NAME"
else
    print_warning "Service is not enabled"
fi

# Remove systemd service file
if [ -f "$SERVICE_FILE" ]; then
    print_status "Removing systemd service file..."
    rm -f "$SERVICE_FILE"
    systemctl daemon-reload
else
    print_warning "Service file not found: $SERVICE_FILE"
fi

# Remove service files
if [ -d "$INSTALL_DIR" ]; then
    print_status "Removing service installation directory..."
    rm -rf "$INSTALL_DIR"
else
    print_warning "Installation directory not found: $INSTALL_DIR"
fi

# Ask about log and data directories
echo ""
read -p "Remove log directory ($LOG_DIR)? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -d "$LOG_DIR" ]; then
        print_status "Removing log directory..."
        rm -rf "$LOG_DIR"
    else
        print_warning "Log directory not found: $LOG_DIR"
    fi
else
    print_status "Keeping log directory: $LOG_DIR"
fi

read -p "Remove data directory ($DATA_DIR)? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -d "$DATA_DIR" ]; then
        print_status "Removing data directory..."
        rm -rf "$DATA_DIR"
    else
        print_warning "Data directory not found: $DATA_DIR"
    fi
else
    print_status "Keeping data directory: $DATA_DIR"
fi

# Ask about service user
echo ""
read -p "Remove service user ($SERVICE_USER)? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if id "$SERVICE_USER" &>/dev/null; then
        print_status "Removing service user..."
        userdel "$SERVICE_USER"
    else
        print_warning "Service user not found: $SERVICE_USER"
    fi
else
    print_status "Keeping service user: $SERVICE_USER"
fi

print_status "WCF Service Replacement has been uninstalled successfully!"
echo ""
print_header "Summary:"
echo "  ✓ Service stopped and disabled"
echo "  ✓ Systemd service file removed"
echo "  ✓ Installation directory removed"

if [ -d "$LOG_DIR" ]; then
    echo "  → Log directory preserved: $LOG_DIR"
else
    echo "  ✓ Log directory removed"
fi

if [ -d "$DATA_DIR" ]; then
    echo "  → Data directory preserved: $DATA_DIR"
else
    echo "  ✓ Data directory removed"
fi

if id "$SERVICE_USER" &>/dev/null; then
    echo "  → Service user preserved: $SERVICE_USER"
else
    echo "  ✓ Service user removed"
fi