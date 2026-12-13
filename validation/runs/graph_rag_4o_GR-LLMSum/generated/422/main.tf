# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an Elastic File System (EFS) with a Lifecycle Policy
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs" # Unique identifier for the EFS
  encrypted      = true          # Enable encryption for the EFS
  tags = {
    Name        = "example-efs"
    Environment = "production"
  }

  # Define the lifecycle policy
  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS" # Transition files to IA storage after 30 days
  }
}