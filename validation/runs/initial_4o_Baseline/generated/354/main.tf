provider "aws" {
  region = "us-west-2"
}

# VPC configuration
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Subnet configuration
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

# Security group for RDS
resource "aws_security_group" "rds_sg" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# IAM role for RDS Proxy
resource "aws_iam_role" "rds_proxy_role" {
  name = "rds_proxy_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

# Secrets Manager for credential storage
resource "aws_secretsmanager_secret" "db_secret" {
  name = "db_credentials"

  secret_string = jsonencode({
    username = "admin"
    password = "SuperSecretPassword123!"
  })
}

resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier      = "my-aurora-cluster"
  engine                 = "aurora-mysql"
  master_password        = aws_secretsmanager_secret.db_secret.secret_string["password"]
  master_username        = aws_secretsmanager_secret.db_secret.secret_string["username"]
  skip_final_snapshot    = true
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  db_subnet_group_name = aws_db_subnet_group.aurora_subnet_group.name
}

resource "aws_db_subnet_group" "aurora_subnet_group" {
  name       = "aurora_subnet_group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
}

resource "aws_rds_proxy" "my_proxy" {
  name                     = "my-db-proxy"
  debug_logging            = false
  idle_client_timeout      = 1800
  require_tls             = true
  vpc_security_group_ids   = [aws_security_group.rds_sg.id]
  role_arn                 = aws_iam_role.rds_proxy_role.arn
  vpc_subnet_ids           = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  
  auth {
    auth_scheme              = "SECRETS"
    iam_auth                = true
    secret_arn              = aws_secretsmanager_secret.db_secret.arn
  }
}