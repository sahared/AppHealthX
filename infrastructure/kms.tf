# Get current account ID
data "aws_caller_identity" "current" {}

# Locals
locals {
  timestamp = formatdate("YYYYMMDDhhmmss", timestamp())
  kms_services = {
    ec2     = "ec2.amazonaws.com"
    rds     = "rds.amazonaws.com"
    s3      = "s3.amazonaws.com"
    secrets = "secretsmanager.amazonaws.com"
  }

  root_arn         = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
  rotation_in_days = 90
}

# Reusable KMS Key Block for EC2
resource "aws_kms_key" "ec2_key" {
  description             = "KMS key for EC2 encryption"
  enable_key_rotation     = true
  rotation_period_in_days = local.rotation_in_days
  deletion_window_in_days = 30

  tags = {
    Name = "${var.app_tag}-ec2-kms"
  }

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "EnableRootAccess",
        Effect    = "Allow",
        Principal = { AWS = local.root_arn },
        Action    = "kms:*",
        Resource  = "*"
      },
      {
        Sid    = "AllowAutoScalingService",
        Effect = "Allow",
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
        },
        Action = [
          "kms:CreateGrant", "kms:Decrypt", "kms:DescribeKey",
          "kms:GenerateDataKey*", "kms:ReEncrypt*"
        ],
        Resource = "*"
      },
      {
        Sid       = "AllowEC2InstanceRole",
        Effect    = "Allow",
        Principal = { AWS = aws_iam_role.ec2_s3_access_role.arn },
        Action = [
          "kms:Decrypt", "kms:DescribeKey", "kms:CreateGrant"
        ],
        Resource = "*"
      },
      {
        Sid       = "AllowEBSService",
        Effect    = "Allow",
        Principal = { Service = "ebs.amazonaws.com" },
        Action = [
          "kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*",
          "kms:GenerateDataKey*", "kms:CreateGrant"
        ],
        Resource = "*",
        Condition = {
          StringEquals = {
            "kms:ViaService" = "ec2.${var.aws_region}.amazonaws.com"
          }
        }
      }
    ]
  })
}

resource "aws_kms_alias" "ec2_key_alias" {
  name          = "alias/${var.app_tag}-ec2-key"
  target_key_id = aws_kms_key.ec2_key.key_id
}

# KMS Key for RDS
resource "aws_kms_key" "rds_key" {
  description             = "KMS key for RDS encryption"
  enable_key_rotation     = true
  rotation_period_in_days = local.rotation_in_days

  tags = {
    Name = "${var.app_tag}-rds-kms"
  }

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "EnableRootAccess",
        Effect    = "Allow",
        Principal = { AWS = local.root_arn },
        Action    = "kms:*",
        Resource  = "*"
      },
      {
        Sid       = "AllowRDS",
        Effect    = "Allow",
        Principal = { Service = local.kms_services.rds },
        Action = [
          "kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*",
          "kms:GenerateDataKey*", "kms:DescribeKey"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "rds_key_alias" {
  name          = "alias/${var.app_tag}-rds-key"
  target_key_id = aws_kms_key.rds_key.key_id
}

# KMS Key for S3
resource "aws_kms_key" "s3_key" {
  description             = "KMS key for S3 encryption"
  enable_key_rotation     = true
  rotation_period_in_days = local.rotation_in_days

  tags = {
    Name = "${var.app_tag}-s3-kms"
  }

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "EnableRootAccess",
        Effect    = "Allow",
        Principal = { AWS = local.root_arn },
        Action    = "kms:*",
        Resource  = "*"
      },
      {
        Sid       = "AllowS3",
        Effect    = "Allow",
        Principal = { Service = local.kms_services.s3 },
        Action = [
          "kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*",
          "kms:GenerateDataKey*", "kms:DescribeKey"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "s3_key_alias" {
  name          = "alias/${var.app_tag}-s3-key"
  target_key_id = aws_kms_key.s3_key.key_id
}

# KMS Key for Secrets Manager
resource "aws_kms_key" "secrets_key" {
  description             = "KMS key for Secrets Manager"
  enable_key_rotation     = true
  rotation_period_in_days = local.rotation_in_days

  tags = {
    Name = "${var.app_tag}-secrets-kms"
  }

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "EnableRootAccess",
        Effect    = "Allow",
        Principal = { AWS = local.root_arn },
        Action    = "kms:*",
        Resource  = "*"
      },
      {
        Sid       = "AllowSecretsManager",
        Effect    = "Allow",
        Principal = { Service = local.kms_services.secrets },
        Action = [
          "kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*",
          "kms:GenerateDataKey*", "kms:DescribeKey"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "secrets_key_alias" {
  name          = "alias/${var.app_tag}-secrets-key"
  target_key_id = aws_kms_key.secrets_key.key_id
}
