#!/bin/bash
# Linux Service Installation Script for WCF Service Replacement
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
    echo -e "${BLUE}[SETUP]${NC} $1"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    print_error "This script must be run as root (use sudo)"
    exit 1
fi

print_header "Installing WCF Service Replacement Linux Service"

# Determine binary path
BINARY_PATH=""
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Look for the binary
for path in \
    "$PROJECT_ROOT/WcfService.Host/bin/Release/net9.0/WcfService.Host" \
    "$PROJECT_ROOT/WcfService.Host/bin/Debug/net9.0/WcfService.Host"; do
    if [ -f "$path" ]; then
        BINARY_PATH="$path"
        break
    fi
done

if [ -z "$BINARY_PATH" ]; then
    print_error "Service binary not found. Please build the project first."
    print_error "Expected locations:"
    print_error "  $PROJECT_ROOT/WcfService.Host/bin/Release/net9.0/WcfService.Host"
    print_error "  $PROJECT_ROOT/WcfService.Host/bin/Debug/net9.0/WcfService.Host"
    exit 1
fi

print_status "Found service binary at: $BINARY_PATH"

# Stop existing service if running
if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
    print_warning "Service is currently running. Stopping..."
    systemctl stop "$SERVICE_NAME"
fi

# Disable existing service if enabled
if systemctl is-enabled --quiet "$SERVICE_NAME" 2>/dev/null; then
    print_warning "Service is currently enabled. Disabling..."
    systemctl disable "$SERVICE_NAME"
fi

# Create service user if it doesn't exist
if ! id "$SERVICE_USER" &>/dev/null; then
    print_status "Creating service user: $SERVICE_USER"
    useradd -r -s /bin/false -d "$INSTALL_DIR" "$SERVICE_USER"
else
    print_status "Service user already exists: $SERVICE_USER"
fi

# Create directories
print_status "Creating service directories..."
mkdir -p "$INSTALL_DIR"
mkdir -p "$LOG_DIR"
mkdir -p "$DATA_DIR"

# Copy service binary and dependencies
print_status "Installing service binary..."
cp -r "$(dirname "$BINARY_PATH")"/* "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/WcfService.Host"

# Set ownership
print_status "Setting file permissions..."
chown -R "$SERVICE_USER:$SERVICE_USER" "$INSTALL_DIR"
chown -R "$SERVICE_USER:$SERVICE_USER" "$LOG_DIR"
chown -R "$SERVICE_USER:$SERVICE_USER" "$DATA_DIR"

# Copy systemd service file
print_status "Installing systemd service file..."
cp "$SCRIPT_DIR/wcf-service-replacement.service" "$SERVICE_FILE"

# Reload systemd
print_status "Reloading systemd daemon..."
systemctl daemon-reload

# Enable the service
print_status "Enabling service for automatic startup..."
systemctl enable "$SERVICE_NAME"

# Start the service
print_status "Starting the service..."
systemctl start "$SERVICE_NAME"

# Wait a moment and check status
sleep 2

if systemctl is-active --quiet "$SERVICE_NAME"; then
    print_status "Service started successfully!"
    echo ""
    print_header "Service Information:"
    echo "  Name: $SERVICE_NAME"
    echo "  Status: $(systemctl is-active "$SERVICE_NAME")"
    echo "  Enabled: $(systemctl is-enabled "$SERVICE_NAME")"
    echo "  Install Directory: $INSTALL_DIR"
    echo "  Log Directory: $LOG_DIR"
    echo "  Data Directory: $DATA_DIR"
    echo ""
    print_header "WCF Service Endpoints:"
    echo "  wsHttpBinding: http://localhost:8080/PingService"
    echo "  BasicHttpBinding: http://localhost:8080/PingService/basic"
    echo ""
    print_header "Service Management Commands:"
    echo "  Status:    systemctl status $SERVICE_NAME"
    echo "  Start:     systemctl start $SERVICE_NAME"
    echo "  Stop:      systemctl stop $SERVICE_NAME"
    echo "  Restart:   systemctl restart $SERVICE_NAME"
    echo "  Logs:      journalctl -u $SERVICE_NAME -f"
    echo "  Uninstall: sudo $SCRIPT_DIR/uninstall-linux-service.sh"
else
    print_error "Service failed to start!"
    print_error "Check the service status: systemctl status $SERVICE_NAME"
    print_error "Check the logs: journalctl -u $SERVICE_NAME"
    exit 1
fi