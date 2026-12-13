provider "aws" {
  region = "us-east-1"
}

# Create an Elastic File System (EFS)
resource "aws_efs_file_system" "efs" {
  creation_token = "my-efs"
  tags = {
    Name = "MyEFS"
  }
}

# Define the IAM policy document for the EFS file system
data "aws_iam_policy_document" "efs_policy" {
  statement {
    sid    = "AllowSecureTransportOnly"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
    ]

    resources = [aws_efs_file_system.efs.arn]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["true"]
    }
  }
}

# Attach the policy to the EFS file system
resource "aws_efs_file_system_policy" "efs_policy" {
  file_system_id = aws_efs_file_system.efs.id
  policy         = data.aws_iam_policy_document.efs_policy.json
}