provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "db_subnet_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "db_subnet_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_security_group" "db_sg" {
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

resource "aws_iam_role" "rds_role" {
  name               = "rds_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Principal = {
        Service = "rds.amazonaws.com"
      },
      Effect    = "Allow",
      Sid       = "
    }]
  })
}

resource "aws_secretsmanager_secret" "db_secret" {
  name = "aurora-db-credentials"
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id     = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = "Password@123" # change to a secure password
  })
}

resource "aws_rds_cluster" "my_cluster" {
  cluster_identifier      = "my-aurora-cluster"
  engine                 = "aurora-mysql"
  master_username        = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["username"]
  master_password        = jsondecode(aws_secretsmanager_secret_version.db_secret_version.secret_string)["password"]
  skip_final_snapshot    = true
  backup_retention_period = 5
  preferred_backup_window = "07:00-09:00"
  vpc_security_group_ids  = [aws_security_group.db_sg.id]

  db_subnet_group_name = aws_db_subnet_group.my_db_subnet_group.name
  iam_roles             = [aws_iam_role.rds_role.arn]
}

resource "aws_db_subnet_group" "my_db_subnet_group" {
  name       = "my_db_subnet_group"
  subnet_ids = [aws_subnet.db_subnet_1.id, aws_subnet.db_subnet_2.id]

  tags = {
    Name = "My DB Subnet Group"
  }
}

resource "aws_rds_proxy" "my_proxy" {
  name                   = "my-aurora-proxy"
  role_arn               = aws_iam_role.rds_role.arn
  vpc_subnet_ids         = [aws_subnet.db_subnet_1.id, aws_subnet.db_subnet_2.id]
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  auth {
    auth_scheme = "SECRETS"
    iam_auth   = "ENABLED"
    secret_arn = aws_secretsmanager_secret.db_secret.arn
  }
  require_tls = true
}