provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "rds_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "rds_subnet_a" {
  vpc_id     = aws_vpc.rds_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "rds_subnet_b" {
  vpc_id     = aws_vpc.rds_vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_security_group" "rds_sg" {
  vpc_id = aws_vpc.rds_vpc.id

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

resource "aws_iam_role" "rds_role" {
  name = "rds_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "rds.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_secretsmanager_secret" "db_secret" {
  name = "rds_aurora_mysql_secret"
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id     = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = "SuperSecretPassword123"
  })
}

resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier         = "aurora-cluster"
  engine                    = "aurora-mysql"
  engine_version            = "8.0.mysql_aurora.3.08.0"
  master_username           = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["username"]
  master_password           = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["password"]
  database_name             = "mydatabase"
  skip_final_snapshot       = true
  vpc_security_group_ids    = [aws_security_group.rds_sg.id]

  db_subnet_group_name      = aws_db_subnet_group.rds_subnet_group.id
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-subnet-group"
  subnet_ids = [aws_subnet.rds_subnet_a.id, aws_subnet.rds_subnet_b.id]
}

resource "aws_rds_cluster_proxy" "aurora_proxy" {
  db_cluster_identifier = aws_rds_cluster.aurora_cluster.id
  name                  = "aurora-proxy"
  role_arn             = aws_iam_role.rds_role.arn

  auth {
    auth_scheme = "SECRETS"
    secret_arn = aws_secretsmanager_secret.db_secret.arn
  }

  require_tls = false
}