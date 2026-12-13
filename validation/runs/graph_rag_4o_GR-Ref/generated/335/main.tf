provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an IAM policy document for the monitoring role
data "aws_iam_policy_document" "rds_monitoring_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

# Create an IAM role for RDS enhanced monitoring
resource "aws_iam_role" "rds_monitoring_role" {
  name               = "rds-monitoring-role"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_policy.json
}

# Create a PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_instance" {
  identifier              = "airbyte-test-db"
  engine                  = "postgres"
  engine_version          = "15.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 5
  max_allocated_storage   = 10 # Enable storage autoscaling
  publicly_accessible     = true
  username                = "airbyte_user"
  password                = "securepassword123" # Replace with a secure password
  db_name                 = "airbyte_test_db"
  backup_retention_period = 7 # Retain backups for 7 days
  auto_minor_version_upgrade = true # Enable automatic minor version upgrades
  monitoring_role_arn     = aws_iam_role.rds_monitoring_role.arn
  apply_immediately       = true # Apply changes immediately
  skip_final_snapshot     = true # Skip final snapshot on deletion

  tags = {
    Name        = "AirbyteTestDB"
    Environment = "Test"
  }
}

# Output the RDS endpoint for connection
output "rds_endpoint" {
  value = aws_db_instance.postgresql_instance.endpoint
}