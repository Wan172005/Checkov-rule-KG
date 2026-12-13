# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an Elastic File System (EFS)
resource "aws_efs_file_system" "efs" {
  creation_token = "my-efs-system"
  encrypted      = true

  # Optional lifecycle policy to transition files to Infrequent Access after 30 days
  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "MyEFS"
    Environment = "Production"
  }
}

# Define the EFS system policy using an IAM policy document
data "aws_iam_policy_document" "efs_policy" {
  statement {
    sid    = "AllowSecureAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"] # Allow all AWS principals (can be restricted further)
    }

    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
    ]

    resources = [aws_efs_file_system.efs.arn]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["true"] # Enforce secure transport
    }
  }
}

# Attach the policy to the EFS
resource "aws_efs_file_system_policy" "efs_policy" {
  file_system_id = aws_efs_file_system.efs.id
  policy         = data.aws_iam_policy_document.efs_policy.json
}