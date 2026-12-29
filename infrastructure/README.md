# AppHealthX Infrastructure

AWS cloud infrastructure managed with Terraform (Infrastructure as Code) and automated AMI builds using Packer.

## 🏗️ Architecture Overview
```
┌─────────────────────────────────────────────────────────────────┐
│                          Internet Gateway                        │
└────────────────────────────┬────────────────────────────────────┘
                             │
                ┌────────────▼────────────┐
                │  Application Load       │
                │  Balancer (ALB)         │
                └────────┬────────┬───────┘
                         │        │
        ┌────────────────┴────┐   └──────────────────┐
        │                     │                       │
┌───────▼────────┐   ┌────────▼───────┐   ┌──────────▼──────┐
│   EC2 Instance │   │  EC2 Instance  │   │  EC2 Instance   │
│   (Web Server) │   │  (Web Server)  │   │  (Web Server)   │
└───────┬────────┘   └────────┬───────┘   └──────────┬──────┘
        │                     │                       │
        └─────────────────────┴───────────────────────┘
                              │
                    ┌─────────▼──────────┐
                    │   RDS PostgreSQL   │
                    │   (Multi-AZ)       │
                    └─────────┬──────────┘
                              │
                    ┌─────────▼──────────┐
                    │   S3 Bucket        │
                    │   (File Storage)   │
                    └────────────────────┘
```

## 📁 Directory Structure
```
infrastructure/
├── terraform/
│   ├── main.tf                 # Main Terraform configuration
│   ├── variables.tf            # Input variables
│   ├── outputs.tf              # Output values
│   ├── vpc.tf                  # VPC, subnets, routing
│   ├── ec2.tf                  # EC2, Auto Scaling Groups
│   ├── alb.tf                  # Application Load Balancer
│   ├── rds.tf                  # RDS PostgreSQL database
│   ├── s3.tf                   # S3 bucket for file storage
│   ├── cloudwatch.tf           # CloudWatch alarms, dashboards
│   ├── iam.tf                  # IAM roles and policies
│   ├── security_groups.tf      # Security group rules
│   └── terraform.tfvars.example # Example variable values
│
├── packer/
│   ├── app-ami.pkr.hcl         # Packer template for AMI
│   └── scripts/
│       ├── setup.sh            # Application setup script
│       └── cloudwatch-config.json
│
├── scripts/
│   ├── deploy.sh               # Deployment automation
│   └── destroy.sh              # Cleanup script
│
└── README.md                   # This file
```

## 🚀 Features

### Infrastructure Components

- **VPC Architecture**: Custom VPC with public and private subnets across multiple AZs
- **Auto Scaling**: EC2 Auto Scaling Group (min: 3, max: 5 instances)
- **Load Balancing**: Application Load Balancer for traffic distribution
- **Database**: RDS PostgreSQL with Multi-AZ deployment and encryption
- **Storage**: S3 bucket with versioning and encryption
- **Monitoring**: CloudWatch dashboards, custom metrics, and alarms
- **Security**: IAM roles, Security Groups, encrypted connections

### Automation

- **IaC**: Complete infrastructure defined in Terraform
- **AMI Automation**: Packer builds with application pre-installed
- **CI/CD**: GitHub Actions for automated deployments
- **Scaling Policies**: Auto-scale based on CPU utilization

## 📋 Prerequisites

### Required Tools
```bash
# Terraform
terraform --version  # Should be >= 1.0

# Packer
packer --version     # Should be >= 1.8

# AWS CLI
aws --version        # Should be >= 2.0
```

### AWS Credentials
```bash
# Configure AWS CLI
aws configure

# Or set environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### Required AWS Permissions

Your IAM user/role needs permissions for:
- EC2 (instances, AMIs, security groups)
- VPC (subnets, route tables, internet gateway)
- RDS (database instances)
- S3 (bucket creation and management)
- IAM (role and policy creation)
- CloudWatch (metrics, logs, alarms)
- Auto Scaling (groups, policies)
- Elastic Load Balancing

## 🛠️ Setup Instructions

### Step 1: Clone and Configure
```bash
# Navigate to infrastructure directory
cd infrastructure/terraform

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
nano terraform.tfvars
```

**terraform.tfvars example:**
```hcl
# AWS Configuration
aws_region = "us-east-1"
aws_profile = "default"

# Project Configuration
project_name = "apphealthx"
environment = "dev"

# Network Configuration
vpc_cidr = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]

# EC2 Configuration
instance_type = "t2.micro"
ami_id = "ami-xxxxxxxxx"  # Your custom AMI from Packer

# RDS Configuration
db_instance_class = "db.t3.micro"
db_name = "apphealthx"
db_username = "dbadmin"
db_password = "ChangeThisPassword123!"  # Use secrets manager in production

# Auto Scaling
asg_min_size = 3
asg_max_size = 5
asg_desired_capacity = 3

# S3 Configuration
s3_bucket_name = "apphealthx-storage-unique-12345"

# Tags
tags = {
  Project     = "AppHealthX"
  Environment = "Development"
  ManagedBy   = "Terraform"
}
```

### Step 2: Build Custom AMI with Packer
```bash
# Navigate to packer directory
cd ../packer

# Validate Packer template
packer validate app-ami.pkr.hcl

# Build AMI
packer build app-ami.pkr.hcl

# Note the AMI ID from output
# AMI: ami-0123456789abcdef
```

**Update terraform.tfvars:**
```bash
# Update ami_id in terraform.tfvars with the new AMI ID
ami_id = "ami-0123456789abcdef"
```

### Step 3: Deploy Infrastructure with Terraform
```bash
# Navigate back to terraform directory
cd ../terraform

# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Plan deployment (review changes)
terraform plan

# Apply infrastructure
terraform apply

# Type 'yes' to confirm
```

**Expected output:**
```
Apply complete! Resources: 45 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "apphealthx-alb-123456789.us-east-1.elb.amazonaws.com"
rds_endpoint = "apphealthx-db.xxxxxx.us-east-1.rds.amazonaws.com:5432"
s3_bucket_name = "apphealthx-storage-unique-12345"
```

### Step 4: Verify Deployment
```bash
# Check ALB health
curl http://<alb_dns_name>/health

# Expected response: {"status":"healthy"}

# SSH to an instance (if bastion host configured)
ssh -i your-key.pem ec2-user@<instance-public-ip>

# Check application logs
sudo journalctl -u apphealthx-app -f
```

## 📊 Infrastructure Resources

### Created Resources

After deployment, the following AWS resources are created:

**Networking:**
- 1 VPC
- 2 Public Subnets (Multi-AZ)
- 2 Private Subnets (Multi-AZ)
- 1 Internet Gateway
- 2 NAT Gateways (for high availability)
- Route Tables

**Compute:**
- 1 Launch Template
- 1 Auto Scaling Group (3-5 instances)
- 3-5 EC2 Instances (depends on load)
- 1 Application Load Balancer
- 2 Target Groups

**Database:**
- 1 RDS PostgreSQL Instance (Multi-AZ)
- 1 DB Subnet Group
- Automated backups enabled

**Storage:**
- 1 S3 Bucket (encrypted, versioned)

**Monitoring:**
- CloudWatch Log Groups
- CloudWatch Alarms (CPU, memory, disk)
- CloudWatch Dashboard

**Security:**
- 3+ Security Groups (ALB, EC2, RDS)
- 2+ IAM Roles (EC2, RDS)
- IAM Instance Profiles

## 🔧 Configuration Details

### Auto Scaling Policies
```hcl
# Scale Up Policy
- Metric: CPU Utilization > 70%
- Action: Add 1 instance
- Cooldown: 300 seconds

# Scale Down Policy
- Metric: CPU Utilization < 30%
- Action: Remove 1 instance
- Cooldown: 300 seconds
```

### Security Groups

**ALB Security Group:**
```
Inbound:
- Port 80 (HTTP) from 0.0.0.0/0
- Port 443 (HTTPS) from 0.0.0.0/0

Outbound:
- All traffic to EC2 Security Group
```

**EC2 Security Group:**
```
Inbound:
- Port 3000 from ALB Security Group
- Port 22 (SSH) from specific IP (optional)

Outbound:
- Port 5432 to RDS Security Group
- Port 443 to Internet (for S3, CloudWatch)
```

**RDS Security Group:**
```
Inbound:
- Port 5432 from EC2 Security Group

Outbound:
- None required
```

### CloudWatch Monitoring

**Custom Metrics Collected:**
- API response time
- Database query duration
- S3 operation latency
- Application error rates
- Custom business metrics

**Alarms Configured:**
- High CPU utilization (>80%)
- Low memory available (<20%)
- High error rate (>5%)
- Database connection failures
- Unhealthy target instances

## 🔐 Security Best Practices

### Implemented Security Features

1. **Network Isolation**
   - Private subnets for application and database
   - Public subnets only for load balancer
   - No direct internet access to instances

2. **Encryption**
   - RDS encryption at rest
   - S3 bucket encryption
   - SSL/TLS for data in transit

3. **IAM Best Practices**
   - Least privilege access
   - Instance profiles for EC2
   - No hardcoded credentials

4. **Security Groups**
   - Minimal port exposure
   - Source IP restrictions
   - Layered security

5. **Monitoring & Logging**
   - CloudWatch logs aggregation
   - CloudTrail for audit logs
   - Alarm notifications

### Secrets Management
```bash
# Store sensitive values in AWS Secrets Manager
aws secretsmanager create-secret \
  --name apphealthx/db-password \
  --secret-string "YourSecurePassword123!"

# Reference in Terraform
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "apphealthx/db-password"
}
```

## 🚢 CI/CD Pipeline

### GitHub Actions Workflow

The infrastructure includes automated deployment via GitHub Actions:
```yaml
# .github/workflows/deploy.yml
name: Deploy Infrastructure

on:
  push:
    branches: [main]
    paths:
      - 'infrastructure/**'

jobs:
  packer:
    runs-on: ubuntu-latest
    steps:
      - name: Build AMI
        run: packer build packer/app-ami.pkr.hcl
  
  terraform:
    needs: packer
    runs-on: ubuntu-latest
    steps:
      - name: Terraform Apply
        run: terraform apply -auto-approve
```

### Manual Deployment
```bash
# Deploy script
./scripts/deploy.sh

# This script:
# 1. Builds new AMI with Packer
# 2. Updates Terraform variables
# 3. Applies Terraform changes
# 4. Triggers instance refresh in ASG
```

## 📈 Cost Estimation

**Monthly AWS Costs (Approximate):**

| Resource | Configuration | Monthly Cost |
|----------|--------------|--------------|
| EC2 (3x t2.micro) | 3 instances | ~$25 |
| ALB | Standard | ~$22 |
| RDS (db.t3.micro) | Single-AZ | ~$15 |
| S3 | 10GB storage | ~$0.23 |
| CloudWatch | Logs + Metrics | ~$5 |
| Data Transfer | 10GB out | ~$1 |
| **Total** | | **~$68/month** |

*Note: Costs vary by region and usage. Use AWS Cost Calculator for accurate estimates.*

## 🧪 Testing

### Infrastructure Testing
```bash
# Validate Terraform syntax
terraform validate

# Format Terraform files
terraform fmt -recursive

# Security scanning with tfsec
tfsec .

# Plan without applying
terraform plan -out=tfplan

# Cost estimation with Infracost
infracost breakdown --path .
```

### Packer Testing
```bash
# Validate Packer template
packer validate app-ami.pkr.hcl

# Format Packer file
packer fmt app-ami.pkr.hcl

# Build with debug mode
packer build -debug app-ami.pkr.hcl
```

## 🐛 Troubleshooting

### Common Issues

**Issue: Terraform state locked**
```bash
# Force unlock (use carefully!)
terraform force-unlock <lock-id>
```

**Issue: AMI not found**
```bash
# List your AMIs
aws ec2 describe-images --owners self

# Update ami_id in terraform.tfvars
```

**Issue: Resource limits exceeded**
```bash
# Check service quotas
aws service-quotas list-service-quotas \
  --service-code ec2

# Request quota increase if needed
```

**Issue: Connection timeout to RDS**
```bash
# Verify security group rules
aws ec2 describe-security-groups \
  --group-ids <rds-sg-id>

# Check subnet configuration
aws ec2 describe-subnets \
  --subnet-ids <subnet-id>
```

### Logs and Debugging
```bash
# View CloudWatch logs
aws logs tail /aws/ec2/apphealthx --follow

# Check Auto Scaling activity
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name apphealthx-asg

# View ALB target health
aws elbv2 describe-target-health \
  --target-group-arn <target-group-arn>
```

## 🗑️ Cleanup

### Destroy Infrastructure
```bash
# Navigate to terraform directory
cd terraform

# Plan destruction (review what will be deleted)
terraform plan -destroy

# Destroy all resources
terraform destroy

# Type 'yes' to confirm
```

**Or use cleanup script:**
```bash
./scripts/destroy.sh
```

**⚠️ Warning:** This will delete all resources including databases and S3 buckets. Ensure you have backups!

## 📚 Additional Resources

### Terraform Documentation
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

### AWS Documentation
- [EC2 Auto Scaling](https://docs.aws.amazon.com/autoscaling/ec2/userguide/)
- [Application Load Balancer](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [RDS PostgreSQL](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/)

### Packer Documentation
- [Packer AWS Builder](https://www.packer.io/docs/builders/amazon)

## 🤝 Contributing

For infrastructure changes:
1. Create feature branch
2. Update Terraform files
3. Run `terraform plan` and validate
4. Submit pull request with plan output

## 📄 License

MIT License - See main project LICENSE file

---

**Questions or Issues?** Open an issue in the main repository.
