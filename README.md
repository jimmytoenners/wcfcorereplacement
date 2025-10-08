# WCF Service Replacement

A modern .NET 9.0 replacement for legacy WCF services using CoreWCF. This project provides a complete solution for migrating from traditional WCF services to a modern, cross-platform service implementation.

## 🏗️ Project Structure

- **WcfService.Contracts** - Service contracts and data contracts
- **WcfService.Implementation** - Service implementation logic
- **WcfService.Host** - Main service host application
- **WcfService.ClientTest** - Test client for service validation
- **WcfService.AspireHost** - .NET Aspire orchestration host
- **Scripts** - Installation and management scripts for Windows and Linux

## 🛠️ Prerequisites

### Windows
- [.NET 9.0 SDK](https://dotnet.microsoft.com/download/dotnet/9.0)
- PowerShell 5.1 or later
- Administrator privileges (for service installation)

### Linux
- [.NET 9.0 SDK](https://dotnet.microsoft.com/download/dotnet/9.0)
- systemd (for service management)
- sudo privileges (for service installation)

## 🚀 Building the Project

### 1. Clone the Repository
```bash
git clone https://github.com/jimmytoenners/wcfcorereplacement.git
cd wcfcorereplacement
```

### 2. Restore Dependencies
```bash
dotnet restore
```

### 3. Build the Solution
```bash
# Debug build
dotnet build

# Release build
dotnet build --configuration Release
```

### 4. Run Tests (if available)
```bash
dotnet test
```

## 🏃‍♂️ Running the Service

### Development Mode
```bash
# Run the main service host
dotnet run --project WcfService.Host

# Run with Aspire orchestration
dotnet run --project WcfService.AspireHost
```

### Production Mode
```bash
# Build and run release version
dotnet build --configuration Release
dotnet run --project WcfService.Host --configuration Release
```

### Testing the Service
```bash
# Run the test client
dotnet run --project WcfService.ClientTest
```

## 📦 Installation as a Service

### Windows Service Installation

#### Prerequisites
- Run PowerShell as Administrator
- Ensure the service is built in Release configuration

#### Install Service
```powershell
# Navigate to the Scripts directory
cd Scripts

# Install the service
.\install-windows-service.ps1
```

#### Manage Service
```powershell
# Start the service
.\start-windows-service.ps1

# Stop the service
.\stop-windows-service.ps1

# Uninstall the service
.\uninstall-windows-service.ps1
```

#### Manual Service Management
```powershell
# Using Windows Service Manager
sc start "WCF Service Replacement"
sc stop "WCF Service Replacement"
sc delete "WCF Service Replacement"

# Or using PowerShell
Start-Service "WCF Service Replacement"
Stop-Service "WCF Service Replacement"
```

### Linux Service Installation (systemd)

#### Prerequisites
- Build the service in Release configuration
- Ensure you have sudo privileges

#### Install Service
```bash
# Navigate to the Scripts directory
cd Scripts

# Make the script executable and run
chmod +x install-linux-service.sh
sudo ./install-linux-service.sh
```

#### Manage Service
```bash
# Start the service
sudo systemctl start wcf-service-replacement

# Stop the service
sudo systemctl stop wcf-service-replacement

# Enable service to start on boot
sudo systemctl enable wcf-service-replacement

# Check service status
sudo systemctl status wcf-service-replacement

# View service logs
sudo journalctl -u wcf-service-replacement -f
```

#### Uninstall Service
```bash
# Make the script executable and run
chmod +x uninstall-linux-service.sh
sudo ./uninstall-linux-service.sh
```

## ⚙️ Configuration

### Service Configuration
The service configuration can be modified in:
- `WcfService.Host/appsettings.json` - Main configuration
- `WcfService.Host/appsettings.Production.json` - Production-specific settings

### Service Endpoints
Default endpoints (modify in configuration as needed):
- HTTP: `http://localhost:8080/WcfService`
- Service metadata: `http://localhost:8080/WcfService?wsdl`

### Logging
The service uses .NET's built-in logging framework. Logs are written to:
- **Windows**: Event Log and console (when running interactively)
- **Linux**: systemd journal and console (when running interactively)

## 🐳 Docker Support (Optional)

If you want to containerize the service:

```bash
# Build Docker image
docker build -t wcf-service-replacement .

# Run container
docker run -p 8080:8080 wcf-service-replacement
```

## 🔧 Troubleshooting

### Common Issues

#### Port Already in Use
- Check if another service is using port 8080
- Modify the port in `appsettings.json`
- On Linux: `sudo netstat -tulpn | grep :8080`
- On Windows: `netstat -an | findstr :8080`

#### Permission Issues (Linux)
- Ensure the service user has proper permissions
- Check SELinux policies if enabled
- Verify firewall settings: `sudo ufw allow 8080`

#### Service Won't Start
- Check service logs for detailed error messages
- Verify .NET 9.0 runtime is installed
- Ensure all dependencies are available

#### Windows Service Issues
- Verify PowerShell execution policy: `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned`
- Run PowerShell as Administrator
- Check Windows Event Log for service-related errors

### Getting Help
- Check the service logs for detailed error information
- Ensure all prerequisites are installed
- Verify network connectivity and firewall settings

## 📝 License

This project is licensed under the MIT License - see below for details:

```
MIT License

Copyright (c) 2025 WCF Service Replacement Project

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 🤝 Contributing

We welcome contributions to the WCF Service Replacement project! Here's how you can help:

### Getting Started
1. Fork the repository
2. Clone your fork: `git clone https://github.com/yourusername/wcfcorereplacement.git`
3. Create a feature branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test your changes thoroughly
6. Commit your changes: `git commit -am 'Add some feature'`
7. Push to the branch: `git push origin feature/your-feature-name`
8. Create a Pull Request

### Development Guidelines
- Follow existing code style and conventions
- Write clear, descriptive commit messages
- Add tests for new functionality when applicable
- Update documentation as needed
- Ensure all tests pass before submitting PR

### Code Style
- Use standard .NET coding conventions
- Follow C# naming conventions (PascalCase for classes, camelCase for variables)
- Add XML documentation comments for public APIs
- Keep methods focused and reasonably sized

### Reporting Issues
When reporting issues, please include:
- Operating system and version
- .NET version
- Steps to reproduce the issue
- Expected vs actual behavior
- Any relevant error messages or logs

### Feature Requests
We're always interested in new feature ideas! Please:
- Check if the feature already exists or is planned
- Describe the use case and expected behavior
- Consider contributing the implementation yourself

Thank you for contributing!
