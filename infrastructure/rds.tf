# Generate random password for RDS
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Create DB parameter group
resource "aws_db_parameter_group" "postgres_param_group" {
  name   = "postgres-param-group"
  family = "postgres15"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  tags = {
    Name = "postgres-param-group"
  }
}

# Create DB subnet group using existing private subnets
resource "aws_db_subnet_group" "private_db_subnet_group" {
  name       = "private-db-subnet-group"
  subnet_ids = [aws_subnet.private_subnet.id, aws_subnet.private_subnet2.id]

  tags = {
    Name = "Private DB subnet group"
  }
}

# Create RDS instance
resource "aws_db_instance" "postgres_db" {
  identifier             = "csye6225"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp2"
  username               = "csye6225"
  password               = random_password.db_password.result
  db_subnet_group_name   = aws_db_subnet_group.private_db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.database_sg.id]
  publicly_accessible    = false
  db_name                = "csye6225"
  parameter_group_name   = aws_db_parameter_group.postgres_param_group.name
  skip_final_snapshot    = true
  multi_az               = false

  # Enable KMS encryption for storage
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds_key.arn

  tags = {
    Name = "csye6225-postgres"
  }
}

# Store database credentials in Secret Manager
resource "aws_secretsmanager_secret" "db_credentials" {
  name        = "${var.app_tag}-db-credentials-${local.timestamp}"
  description = "Database credentials for webapp"
  kms_key_id  = aws_kms_key.secrets_key.arn
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "csye6225"
    password = random_password.db_password.result
    host     = aws_db_instance.postgres_db.address
    port     = aws_db_instance.postgres_db.port
    database = aws_db_instance.postgres_db.db_name
  })
}