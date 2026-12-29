#!/bin/bash

# Update the package lists for upgrades
echo "Updating package lists..."
sudo apt update -y

# Upgrade the packages on the system
echo "Upgrading packages..."
sudo apt upgrade -y

# Install the PostgreSQL
echo "Installing PostgreSQL..."
sudo apt install postgresql postgresql-contrib -y

# Create the database in PostgreSQL (Check if database exists first)
DB_NAME="health_check_db"
echo "Creating database $DB_NAME in PostgreSQL..."
DB_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'")
if [ "$DB_EXISTS" != "1" ]; then
    sudo -u postgres psql -c "CREATE DATABASE $DB_NAME;"
    echo "Database $DB_NAME created successfully."
else
    echo "Database $DB_NAME already exists. Skipping creation."
fi

# Create a new Linux group for the application
GROUP_NAME="csye6225"
echo "Creating a new group '$GROUP_NAME'..."
if ! grep -q $GROUP_NAME /etc/group; then
    sudo groupadd $GROUP_NAME
    echo "Group $GROUP_NAME created."
else
    echo "Group $GROUP_NAME already exists."
fi

# Create a new user for the application
USER_NAME="csye6225_user"
echo "Creating a new user '$USER_NAME'..."
if ! id "$USER_NAME" &>/dev/null; then
    sudo useradd -m -g $GROUP_NAME $USER_NAME
    echo "User $USER_NAME created."
else
    echo "User $USER_NAME already exists."
fi

# Set a password for the new user
echo "Setting password for the new user..."
echo "$USER_NAME:aditya" | sudo chpasswd

# Create the directory for the application
APP_DIR="/opt/csye6225"
echo "Creating directory $APP_DIR..."
sudo mkdir -p $APP_DIR


echo "Note: Please upload the zip file manually to $APP_DIR using scp"

# Unzip the application in /opt/csye6225
echo "Unzipping application into $APP_DIR..."
if [ -f "$APP_DIR/Aditya_Pimpalkar_002060468_02.zip" ]; then
    sudo unzip "$APP_DIR/Aditya_Pimpalkar_002060468_02.zip" -d "$APP_DIR"
    echo "Application unzipped successfully."
else
    echo "Zip file application.zip not found in $APP_DIR. Please check if the file is uploaded correctly."
    exit 1
fi

# Update the permissions of the folder and artifacts
echo "Updating permissions of the $APP_DIR directory..."
sudo chown -R $USER_NAME:$GROUP_NAME $APP_DIR
sudo chmod -R 755 $APP_DIR

echo "Setup completed successfully!"