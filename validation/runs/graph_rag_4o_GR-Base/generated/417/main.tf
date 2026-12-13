provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "example" {
  cluster_identifier      = "example-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.10.2"
  database_name           = "exampledb"
  master_username         = "admin"
  master_password         = "securepassword123"
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  storage_encrypted       = true

  # Enable storage autoscaling (Aurora automatically handles this)
  scaling_configuration {
    auto_pause             = true
    max_capacity           = 16
    min_capacity           = 2
    seconds_until_auto_pause = 300
  }

  tags = {
    Name = "example-cluster"
  }
}

resource "aws_rds_cluster_instance" "example_instance" {
  cluster_identifier = aws_rds_cluster.example.id
  instance_class     = "db.t3.medium"
  engine             = aws_rds_cluster.example.engine

  tags = {
    Name = "example-instance"
  }
}

resource "aws_iam_role" "rds_access_role" {
  name = "rds-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "rds-access-role"
  }
}

resource "aws_iam_role_policy_attachment" "rds_access_policy" {
  role       = aws_iam_role.rds_access_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSFullAccess"
}