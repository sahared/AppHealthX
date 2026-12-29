#!/bin/bash

# Install required packages
apt-get update -y
apt-get install -y awscli jq postgresql-client

# Get DB credentials from Secrets Manager
echo "Retrieving database credentials from Secrets Manager..."
SECRET_VALUE=$(aws secretsmanager get-secret-value --secret-id ${secret_name} --region ${aws_region} --query SecretString --output text)

# Extract values
DB_HOST=$(echo $SECRET_VALUE | jq -r '.host')
DB_PORT=$(echo $SECRET_VALUE | jq -r '.port')
DB_NAME=$(echo $SECRET_VALUE | jq -r '.database')
DB_USER=$(echo $SECRET_VALUE | jq -r '.username')
DB_PASSWORD=$(echo $SECRET_VALUE | jq -r '.password')

# Create environment file with retrieved credentials
cat > /opt/webapp/.env << EOL
NODE_ENV=production
PORT=8080
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
S3_BUCKET=${s3_bucket}
EOL

# Set proper permissions
chmod 600 /opt/webapp/.env
chown csye6225:csye6225 /opt/webapp/.env

# Update config.json if it exists
if [ -f "/opt/webapp/config/config.json" ]; then
  # Use jq to properly update the JSON file with SSL configuration
  jq '.development.host = "'$DB_HOST'" |
      .development.database = "'$DB_NAME'" |
      .development.username = "'$DB_USER'" |
      .development.password = "'$DB_PASSWORD'" |
      .development.dialectOptions = {"ssl": {"require": true, "rejectUnauthorized": false}} |
      .test.host = "'$DB_HOST'" |
      .test.database = "'$DB_NAME'" |
      .test.username = "'$DB_USER'" |
      .test.password = "'$DB_PASSWORD'" |
      .test.dialectOptions = {"ssl": {"require": true, "rejectUnauthorized": false}} |
      .production.host = "'$DB_HOST'" |
      .production.database = "'$DB_NAME'" |
      .production.username = "'$DB_USER'" |
      .production.password = "'$DB_PASSWORD'" |
      .production.dialectOptions = {"ssl": {"require": true, "rejectUnauthorized": false}}' /opt/webapp/config/config.json > /tmp/config.json.new

  # Replace the original file if jq succeeds
  if [ $? -eq 0 ]; then
    mv /tmp/config.json.new /opt/webapp/config/config.json
    # Set proper permissions
    chown csye6225:csye6225 /opt/webapp/config/config.json
  else
    echo "Error updating config.json with jq, falling back to sed method"

    # Fallback to sed, but now we ensure we add commas
    sed -i 's/"host": "localhost"/"host": "'$DB_HOST'"/g' /opt/webapp/config/config.json
    sed -i 's/"database": "health_check_db"/"database": "'$DB_NAME'"/g' /opt/webapp/config/config.json
    sed -i 's/"username": "postgres"/"username": "'$DB_USER'"/g' /opt/webapp/config/config.json
    sed -i 's/"password": "postgres"/"password": "'$DB_PASSWORD'"/g' /opt/webapp/config/config.json

    # First, add a comma after dialect: postgres
    sed -i 's/"dialect": "postgres"/"dialect": "postgres",/g' /opt/webapp/config/config.json

    # Then add the dialectOptions
    sed -i '/"dialect": "postgres",/a\    "dialectOptions": { "ssl": { "require": true, "rejectUnauthorized": false } }' /opt/webapp/config/config.json
  fi
fi

# Check which user the webapp service runs as
WEBAPP_USER=$(systemctl show -p User webapp | cut -d= -f2)
if [ -z "$WEBAPP_USER" ]; then
  # If not specified, it runs as root
  WEBAPP_USER="root"
  WEBAPP_GROUP="root"
else
  # Get the group for this user
  WEBAPP_GROUP=$(id -gn $WEBAPP_USER)
fi

echo "Webapp service runs as user: $WEBAPP_USER and group: $WEBAPP_GROUP"

# Create application log directories with correct permissions
# First, create /var/log/application
mkdir -p /var/log/application
chmod 775 /var/log/application  # Give more permissive access
chown $WEBAPP_USER:$WEBAPP_GROUP /var/log/application

# Also create a logs directory in the webapp folder as fallback
mkdir -p /opt/webapp/logs
chmod 775 /opt/webapp/logs
chown $WEBAPP_USER:$WEBAPP_GROUP /opt/webapp/logs

# Install CloudWatch Agent
apt-get update
apt-get install -y collectd
wget https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i amazon-cloudwatch-agent.deb
systemctl enable amazon-cloudwatch-agent

# Get instance ID for CloudWatch configuration using metadata service
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)

# Configure CloudWatch agent
mkdir -p /opt/aws/cloudwatch
cat > /opt/aws/cloudwatch/cloudwatch-agent-config.json << EOF
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/application/app.log",
            "log_group_name": "webapp-application-logs",
            "log_stream_name": "$INSTANCE_ID-application-logs",
            "retention_in_days": 14
          },
          {
            "file_path": "/var/log/application/error.log",
            "log_group_name": "webapp-application-logs",
            "log_stream_name": "$INSTANCE_ID-error-logs",
            "retention_in_days": 14
          },
          {
            "file_path": "/var/log/application/api.log",
            "log_group_name": "webapp-api-logs",
            "log_stream_name": "$INSTANCE_ID-api-logs",
            "retention_in_days": 14
          },
          {
            "file_path": "/opt/webapp/logs/app.log",
            "log_group_name": "webapp-application-logs",
            "log_stream_name": "$INSTANCE_ID-application-logs-fallback",
            "retention_in_days": 14
          },
          {
            "file_path": "/opt/webapp/logs/error.log",
            "log_group_name": "webapp-application-logs",
            "log_stream_name": "$INSTANCE_ID-error-logs-fallback",
            "retention_in_days": 14
          },
          {
            "file_path": "/opt/webapp/logs/api.log",
            "log_group_name": "webapp-api-logs",
            "log_stream_name": "$INSTANCE_ID-api-logs-fallback",
            "retention_in_days": 14
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "CustomApplicationMetrics",
    "metrics_collected": {
      "statsd": {
        "service_address": ":8125",
        "metrics_collection_interval": 10,
        "metrics_aggregation_interval": 60
      },
      "cpu": {
        "resources": [
          "*"
        ],
        "measurement": [
          "usage_active",
          "usage_idle"
        ],
        "metrics_collection_interval": 60
      },
      "mem": {
        "measurement": [
          "used_percent"
        ],
        "metrics_collection_interval": 60
      },
      "disk": {
        "resources": [
          "/"
        ],
        "measurement": [
          "used_percent"
        ],
        "metrics_collection_interval": 60
      }
    },
    "append_dimensions": {
      "InstanceId": "$INSTANCE_ID"
    }
  }
}
EOF

# Start CloudWatch agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/opt/aws/cloudwatch/cloudwatch-agent-config.json
systemctl restart amazon-cloudwatch-agent

# Make sure webapp systemd service is properly configured
if [ -f "/etc/systemd/system/webapp.service" ]; then
  # Create a directory for the webapp service to store logs if it can't access /var/log
  mkdir -p /opt/webapp/logs
  chmod 775 /opt/webapp/logs
  chown $WEBAPP_USER:$WEBAPP_GROUP /opt/webapp/logs

  # Reload systemd to apply any changes
  systemctl daemon-reload
fi

# Restart webapp service
systemctl restart webapp

# Output status for debugging
echo "Application log directory permissions:"
ls -la /var/log/application
echo "CloudWatch agent status:"
systemctl status amazon-cloudwatch-agent
echo "Webapp service status:"
systemctl status webapp