# AppHealthX - Cloud-Native Web Service Health Monitoring

Enterprise-grade cloud application demonstrating AWS infrastructure automation, auto-scaling, and comprehensive observability.

## 🏗️ Architecture Overview

AppHealthX is a production-ready cloud-native application showcasing modern DevOps and cloud engineering practices:

- **Auto-scaling Infrastructure**: EC2 instances (3-5) with Application Load Balancer
- **Infrastructure as Code**: Complete AWS stack managed with Terraform
- **CI/CD Pipeline**: Automated AMI builds with Packer and GitHub Actions
- **Comprehensive Monitoring**: CloudWatch metrics, logs, and custom dashboards
- **High Availability**: Multi-AZ deployment with fault tolerance

## 📁 Repository Structure
```
AppHealthX/
├── infrastructure/     # AWS infrastructure managed with Terraform & Packer
│   ├── terraform/      # IaC for VPC, EC2, RDS, S3, CloudWatch
│   ├── packer/         # AMI build templates
│   └── README.md       # Infrastructure setup guide
│
└── webapp/            # Node.js REST API application
    ├── src/           # Application source code
    ├── tests/         # Test suites
    └── README.md      # Application setup guide
```

## 🚀 Key Features

### Infrastructure
- **Terraform IaC**: VPC with public/private subnets, auto-scaling groups, ALB
- **Auto-scaling**: Dynamic scaling based on CPU utilization (min 3, max 5 instances)
- **Monitoring**: CloudWatch dashboards, custom metrics (StatsD), structured logging
- **Security**: IAM roles, Security Groups, encrypted RDS, SSL connections
- **CI/CD**: Automated AMI creation and deployment pipeline

### Application
- **RESTful API**: File management endpoints (upload, retrieve, delete)
- **Database**: PostgreSQL RDS with connection pooling
- **Storage**: S3 integration for scalable file storage
- **Observability**: Winston logging, custom CloudWatch metrics
- **Error Handling**: Comprehensive error responses and validation

## 📊 Tech Stack

**Cloud Infrastructure**
- AWS: EC2, RDS (PostgreSQL), S3, CloudWatch, VPC, Auto Scaling, ALB
- IaC: Terraform, Packer
- CI/CD: GitHub Actions

**Application**
- Runtime: Node.js, Express.js
- Database: PostgreSQL, Sequelize ORM
- Monitoring: Winston (logging), StatsD (metrics)
- Testing: Jest, Supertest

## 🛠️ Getting Started

### Prerequisites
- AWS Account with appropriate IAM permissions
- Terraform (>= 1.0)
- Packer (>= 1.8)
- Node.js (>= 18.x)
- PostgreSQL (for local development)

### Quick Start

1. **Infrastructure Setup**
```bash
   cd infrastructure
   # Follow setup instructions in infrastructure/README.md
```

2. **Application Development**
```bash
   cd webapp
   npm install
   # Follow setup instructions in webapp/README.md
```

See detailed setup guides in respective directories.

## 📈 Performance Metrics

- **API Response Time**: <200ms average
- **Availability**: 99.9% uptime (multi-AZ deployment)
- **Scalability**: Auto-scales from 3 to 5 instances based on load
- **Database**: Optimized queries with connection pooling
- **Monitoring**: Real-time metrics and alerting

## 🔐 Security Features

- IAM roles with least-privilege access
- Encrypted RDS instances with SSL connections
- VPC security groups with restricted traffic flow
- Secrets management (no hardcoded credentials)
- S3 bucket policies and access controls

## 📝 Documentation

- [Infrastructure Setup](./infrastructure/README.md) - Terraform, Packer, AWS configuration
- [Application Guide](./webapp/README.md) - API endpoints, database schema, development

## 🤝 Development

This project demonstrates enterprise-level cloud architecture patterns and is designed for educational and portfolio purposes.

## 📄 License

MIT License - See individual component directories for details

---

**Built with** ☁️ **AWS** | 🔧 **Terraform** | 🚀 **Node.js**
