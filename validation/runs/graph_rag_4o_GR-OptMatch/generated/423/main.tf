# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an Elastic File System (EFS)
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs-token" # Unique token for idempotency
  encrypted      = true               # Enable encryption for the file system
  performance_mode = "generalPurpose" # Default performance mode
  tags = {
    Name = "example-efs"
  }
}

# Define IAM Policy Document for the EFS File System
data "aws_iam_policy_document" "efs_policy" {
  statement {
    sid    = "AllowSecureTransport"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"] # Allow all principals
    }

    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
    ]

    resources = [aws_efs_file_system.example.arn] # Reference the EFS ARN

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["true"] # Require secure transport
    }
  }
}

# Attach the Policy to the EFS File System
resource "aws_efs_file_system_policy" "example_policy" {
  file_system_id = aws_efs_file_system.example.id # Reference the EFS ID
  policy         = data.aws_iam_policy_document.efs_policy.json
}