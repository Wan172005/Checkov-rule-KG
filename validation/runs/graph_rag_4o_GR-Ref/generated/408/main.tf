provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
data "aws_iam_policy_document" "kendra_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["kendra.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kendra_role" {
  name               = "kendra_role"
  assume_role_policy = data.aws_iam_policy_document.kendra_assume_role_policy.json
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "postgres_instance" {
  allocated_storage    = 20
  max_allocated_storage = 100
  storage_type         = "gp2"
  instance_class       = "db.t4g.large"
  engine               = "postgres"
  engine_version       = "13.7"
  username             = "admin"
  password             = "securepassword123"
  db_name              = "mydatabase"
  parameter_group_name = "default.postgres13"
  skip_final_snapshot  = true
  publicly_accessible  = false
  multi_az             = false
  deletion_protection  = false
  tags = {
    Environment = "Development"
    Project     = "TerraformSetup"
  }
}