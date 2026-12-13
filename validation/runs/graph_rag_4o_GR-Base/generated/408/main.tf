provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
resource "aws_iam_role" "kendra_role" {
  name = "kendra-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Kendra Role
resource "aws_iam_policy" "kendra_policy" {
  name        = "kendra-policy"
  description = "Policy for Kendra to access CloudWatch logs and metrics"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "cloudwatch:PutMetricData"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "kendra_policy_attachment" {
  role       = aws_iam_role.kendra_role.name
  policy_arn = aws_iam_policy.kendra_policy.arn
}

# Amazon Kendra Index
resource "aws_kendra_index" "example" {
  name        = "example-kendra-index"
  description = "Kendra Index for document search"
  edition     = "DEVELOPER_EDITION"
  role_arn    = aws_iam_role.kendra_role.arn

  tags = {
    Environment = "Development"
  }
}

# RDS Instance for PostgreSQL
resource "aws_db_instance" "postgresql" {
  allocated_storage    = 20
  db_name              = "mydatabase"
  engine               = "postgres"
  engine_version       = "13.4"
  instance_class       = "db.t4g.large"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.postgres13"
  skip_final_snapshot  = true

  tags = {
    Environment = "Production"
  }
}