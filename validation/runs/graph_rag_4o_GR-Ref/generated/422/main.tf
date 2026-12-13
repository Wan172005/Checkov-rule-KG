# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Create an AWS EFS File System with Lifecycle Policy
resource "aws_efs_file_system" "example" {
  creation_token = "my-efs-lifecycle-policy"
  encrypted      = true
  performance_mode = "generalPurpose" # Default performance mode
  throughput_mode  = "bursting"       # Default throughput mode

  # Tags for identification
  tags = {
    Name        = "example-efs"
    Environment = "production"
  }

  # Lifecycle Policy: Transition files to IA storage class after 30 days
  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }
}