provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "default" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "subnet_a" {
  vpc_id     = aws_vpc.default.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id     = aws_vpc.default.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_security_group" "rds_security_group" {
  vpc_id = aws_vpc.default.id
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}

resource "aws_iam_role" "rds_role" {
  name = "rds_role"
  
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

resource "aws_secretsmanager_secret" "db_secret" {
  name = "aurora_db_credentials"
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id     = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = "password123"
  })
}

resource "aws_rds_cluster" "aurora" {
  cluster_identifier      = "aurora-cluster"
  engine                 = "aurora-mysql"
  master_username        = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["username"]
  master_password        = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["password"]
  skip_final_snapshot    = false
  final_snapshot_identifier = "snapshot"
  vpc_security_group_ids = [aws_security_group.rds_security_group.id]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  cluster_identifier = aws_rds_cluster.aurora.id
  instance_class    = "db.r5.large"
  engine            = aws_rds_cluster.aurora.engine
  publicly_accessible = false
}

resource "aws_db_proxy" "aurora_proxy" {
  name                = "aurora-proxy"
  debug_logging       = true
  role_arn            = aws_iam_role.rds_role.arn
  vpc_subnet_ids      = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  vpc_security_group_ids = [aws_security_group.rds_security_group.id]

  auth {
    auth_scheme     = "SECRETS"
    iam_auth        = "ENABLED"
    secret_arn      = aws_secretsmanager_secret.db_secret.arn
  }

  require_tls       = true
}