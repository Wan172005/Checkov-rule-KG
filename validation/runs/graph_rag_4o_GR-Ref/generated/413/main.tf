# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create an IAM role for DLM lifecycle policy (if needed)
data "aws_iam_policy_document" "dlm_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["dlm.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dlm_role" {
  name               = "dlm-lifecycle-role"
  assume_role_policy = data.aws_iam_policy_document.dlm_assume_role_policy.json
}

# Create an RDS instance from a snapshot
resource "aws_db_instance" "from_snapshot" {
  instance_class       = "db.t3.micro" # Specify the instance type
  snapshot_identifier  = "existing-snapshot-id" # Replace with the actual snapshot ID
  allocated_storage    = 20 # Specify storage size (optional, depends on snapshot)
  engine               = "mysql" # Specify the database engine (e.g., MySQL, PostgreSQL)
  engine_version       = "8.0" # Specify the engine version (optional, depends on snapshot)
  username             = "admin" # Specify the username (optional, depends on snapshot)
  password             = "password123" # Specify the password (optional, depends on snapshot)
  skip_final_snapshot  = true # Skip final snapshot on deletion
  publicly_accessible  = false # Ensure the database is not publicly accessible
  vpc_security_group_ids = [] # Add security group IDs if needed
  tags = {
    Name = "RDS-from-snapshot"
  }
}

# Optional: Create a snapshot if it doesn't already exist
resource "aws_db_snapshot" "example_snapshot" {
  db_instance_identifier = "existing-db-instance-id" # Replace with the actual DB instance ID
  db_snapshot_identifier = "example-snapshot-id" # Replace with the desired snapshot ID
  tags = {
    Name = "ExampleSnapshot"
  }
}