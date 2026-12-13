provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Create subnets
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

# Create a security group
resource "aws_security_group" "aurora_sg" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create a KMS key for Secrets Manager
resource "aws_kms_key" "aurora_key" {
  description = "KMS key for Aurora MySQL cluster secrets"
}

# Create an Aurora MySQL cluster
resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier            = "aurora-mysql-cluster"
  engine                        = "aurora-mysql"
  engine_version                = "8.0.mysql_aurora.3.08.0"
  database_name                 = "mydatabase"
  master_username               = "admin"
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.aurora_key.key_id
  vpc_security_group_ids        = [aws_security_group.aurora_sg.id]
  db_subnet_group_name          = aws_db_subnet_group.aurora_subnet_group.name
}

# Create a DB subnet group
resource "aws_db_subnet_group" "aurora_subnet_group" {
  name       = "aurora-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
}

# Create an IAM role for the DB proxy
resource "aws_iam_role" "db_proxy_role" {
  name               = "db-proxy-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role for Secrets Manager access
resource "aws_iam_policy" "db_proxy_policy" {
  name        = "db-proxy-policy"
  description = "Policy for DB proxy to access Secrets Manager"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "db_proxy_policy_attachment" {
  role       = aws_iam_role.db_proxy_role.name
  policy_arn = aws_iam_policy.db_proxy_policy.arn
}

# Create a Secrets Manager secret for the DB proxy
resource "aws_secretsmanager_secret" "db_proxy_secret" {
  name = "db-proxy-secret"
}

resource "aws_secretsmanager_secret_version" "db_proxy_secret_version" {
  secret_id = aws_secretsmanager_secret.db_proxy_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = "securepassword123"
  })
}

# Create a DB proxy
resource "aws_db_proxy" "aurora_proxy" {
  name             = "aurora-proxy"
  debug_logging    = true
  engine_family    = "MYSQL"
  vpc_security_group_ids = [aws_security_group.aurora_sg.id]
  vpc_subnet_ids   = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  role_arn         = aws_iam_role.db_proxy_role.arn

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "REQUIRED"
    secret_arn  = aws_secretsmanager_secret.db_proxy_secret.arn
  }
}