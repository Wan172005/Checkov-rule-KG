# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an Elastic File System (EFS) with a lifecycle policy
resource "aws_efs_file_system" "example" {
  creation_token = "my-efs-lifecycle-policy" # Unique token for idempotent creation
  encrypted      = true                     # Enable encryption for the file system
  performance_mode = "generalPurpose"       # Default performance mode

  # Lifecycle policy to transition files to Infrequent Access (IA) storage class
  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"      # Transition files to IA after 30 days
  }

  tags = {
    Name        = "example-efs"
    Environment = "production"
  }
}