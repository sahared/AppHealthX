#!/bin/bash
set -e

# Avoid debconf warnings
export DEBIAN_FRONTEND=noninteractive

echo "Starting provisioning..."

# Install system dependencies
echo "Installing system dependencies..."
sudo apt-get update -y || { echo 'APT update failed'; exit 1; }
sudo apt-get install -y curl wget gnupg lsb-release ca-certificates unzip || { echo 'Installing dependencies failed'; exit 1; }

echo "Installing AWS CLI..."
sudo apt-get update -y
sudo apt-get install -y awscli

# Create non-login user for application (only if it doesn't exist)
echo "Creating csye6225 user..."
getent group csye6225 > /dev/null || sudo groupadd csye6225
getent passwd csye6225 > /dev/null || sudo useradd -g csye6225 -s /usr/sbin/nologin csye6225

# Install Node.js
echo "Installing Node.js ${NODE_VERSION}..."
curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | sudo -E bash - || { echo 'Node.js setup failed'; exit 1; }
sudo apt-get install -y nodejs || { echo 'Node.js installation failed'; exit 1; }

# Setup application directory
echo "Setting up application..."
sudo mkdir -p /opt/webapp || { echo 'Creating app directory failed'; exit 1; }

# Make sure the directory is empty
sudo rm -rf /opt/webapp/* || true

# Unzip the application to the destination directory
echo "Extracting application files..."
sudo unzip -o /tmp/app.zip -d /opt/webapp/ || { echo 'Unzip failed'; exit 1; }


#Install dependencies
echo "Installing Node.js dependencies..."
cd /opt/webapp
sudo npm install --production || { echo 'npm install failed'; exit 1; }

# Set ownership
echo "Setting ownership..."
sudo chown -R csye6225:csye6225 /opt/webapp || { echo 'Changing ownership failed'; exit 1; }

# Create a placeholder .env file (will be overwritten by EC2 user data)
sudo bash -c "cat > /opt/webapp/.env << EOL
NODE_ENV=production
PORT=${APP_PORT}
# Database settings will be provided by EC2 user data
EOL"

# Set proper permissions on the .env file
sudo chmod 600 /opt/webapp/.env || { echo 'Setting environment file permissions failed'; exit 1; }
sudo chown csye6225:csye6225 /opt/webapp/.env || { echo 'Changing .env ownership failed'; exit 1; }

# Setup systemd service
echo "Configuring systemd service..."
sudo cp /tmp/webapp.service /etc/systemd/system/webapp.service || { echo 'Copying service file failed'; exit 1; }

# Make sure systemd service file has correct line breaks
sudo sed -i 's/\r$//' /etc/systemd/system/webapp.service || { echo 'Fixing line breaks failed'; exit 1; }

# Update port in service file if needed
sudo sed -i "s/PORT=8080/PORT=${APP_PORT}/g" /etc/systemd/system/webapp.service || { echo 'Service file PORT config failed'; exit 1; }

# Reload systemd
echo "Reloading systemd..."
sudo systemctl daemon-reload || { echo 'Systemd reload failed'; exit 1; }
sudo systemctl enable webapp.service || { echo 'Service enable failed'; exit 1; }

echo "Provisioning complete!"