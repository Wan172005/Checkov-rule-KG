provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier      = "my-mysql-cluster"
  engine                 = "mysql"
  engine_version         = "8.0"
  master_username        = "admin"
  master_user_password   = "SuperSecretPassword123!"
  database_name          = "mydatabase"
  allocated_storage       = 100
  skip_final_snapshot    = true

  # Define the availability zones
  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]

  tags = {
    Name = "my-mysql-cluster"
  }
}

resource "aws_rds_cluster_instance" "mysql_instance" {
  count               = 3
  cluster_identifier  = aws_rds_cluster.mysql_cluster.id
  instance_class      = "db.t3.medium"
  engine             = "mysql"
  engine_version     = "8.0"

  allocated_storage   = 100

  tags = {
    Name = "my-mysql-instance-${count.index}"
  }
}

resource "aws_iam_role" "rds_role" {
  name               = "rds_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_role_policy" "rds_policy" {
  name = "rds_policy"
  role = aws_iam_role.rds_role.id

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "*"
      }
    ]
  })
}