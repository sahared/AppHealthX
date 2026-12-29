# packer/ubuntu.pkr.hcl

# Variable declarations
variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "aws_access_key" {
  type      = string
  default   = null
  sensitive = true
}


variable "aws_secret_key" {
  type      = string
  default   = null
  sensitive = true
}

variable "gcp_project_id" {
  type    = string
  default = "focus-hulling-448823-t2"
}

variable "gcp_credentials_json" {
  type      = string
  default   = null
  sensitive = true
}

variable "gcp_zone" {
  type    = string
  default = "us-central1-a"
}


variable "node_version" {
  type    = string
  default = "20"
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "db_password" {
  type      = string
  default   = null
  sensitive = true
}

packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1.2"
    }
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = "~> 1.1"
    }
  }
}

# AWS Source
source "amazon-ebs" "ubuntu" {
  region        = var.aws_region
  instance_type = "t2.micro"
  ami_name      = "webapp-ami-{{timestamp}}"
  ssh_username  = "ubuntu"
  ssh_timeout   = "2m"

  # Use variables for AWS keys - these should be set at runtime
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-jammy-22.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"] # Canonical
  }

  # Use default VPC
  vpc_filter {
    filters = {
      "isDefault" : "true"
    }
  }

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }
}

# GCP Source
source "googlecompute" "ubuntu" {
  project_id          = var.gcp_project_id
  zone                = var.gcp_zone
  image_name          = "webapp-image-{{timestamp}}"
  source_image_family = "ubuntu-2204-lts"
  machine_type        = "e2-micro"
  ssh_username        = "ubuntu"

  credentials_file = var.gcp_credentials_json

  disk_size = 25
  disk_type = "pd-standard"
}


# Build Configuration
build {
  name    = "build-custom-images"
  sources = ["source.amazon-ebs.ubuntu"]
  #   "source.googlecompute.ubuntu"

  provisioner "shell" {
    environment_vars = [
      "DEBIAN_FRONTEND=noninteractive"
    ]
    inline = [
      # Remove and recreate package lists to ensure fresh metadata
      "sudo rm -rf /var/lib/apt/lists/*",
      "sudo apt-get clean",

      # Update package lists with extended timeout
      "sudo apt-get update -y --allow-releaseinfo-change",

      # Install core dependencies
      "sudo apt-get install -y software-properties-common ca-certificates curl gnupg unzip",

      # Install Node.js via NodeSource
      "curl -fsSL https://deb.nodesource.com/setup_${var.node_version}.x | sudo -E bash -",
      "sudo apt-get install -y nodejs",

      # Create non-login user for application
      "sudo groupadd csye6225 || echo 'Group already exists'",
      "sudo useradd -g csye6225 -s /usr/sbin/nologin csye6225 || echo 'User already exists'",

      # Create application directory
      "sudo mkdir -p /opt/webapp"
    ]
  }

  # Copy the pre-built application artifact from GitHub Actions
  provisioner "file" {
    source      = "${path.root}/../app.zip"
    destination = "/tmp/app.zip"
  }

  # Copy the systemd service file
  provisioner "file" {
    source      = "./scripts/webapp.service"
    destination = "/tmp/webapp.service"
  }

  # Setup application and dependencies
  provisioner "shell" {
    script = "./scripts/setup.sh"
    environment_vars = [
      "NODE_VERSION=${var.node_version}",
      "APP_PORT=${var.app_port}"
    ]
  }

  #CloudWatch

  provisioner "shell" {
    inline = [
      "echo Installing CloudWatch Agent...",
      "sudo apt-get update",
      "sudo apt-get install -y collectd",
      "sudo wget https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb",
      "sudo dpkg -i amazon-cloudwatch-agent.deb",
      "sudo systemctl enable amazon-cloudwatch-agent"
    ]
  }

  provisioner "shell" {
    inline = [
      "echo Creating directories for application logs and CloudWatch configuration...",
      "sudo mkdir -p /var/log/application",
      "sudo chmod 755 /var/log/application",
      "sudo chown ubuntu:ubuntu /var/log/application",
      "sudo mkdir -p /opt/aws/cloudwatch"
    ]
  }

  provisioner "file" {
    source      = "${path.root}/scripts/cloudwatch-agent-config.json"
    destination = "/tmp/cloudwatch-agent-config.json"
  }

  provisioner "shell" {
    inline = [
      "sudo mv /tmp/cloudwatch-agent-config.json /opt/aws/cloudwatch/",
      "sudo chmod 644 /opt/aws/cloudwatch/cloudwatch-agent-config.json"
    ]
  }
}