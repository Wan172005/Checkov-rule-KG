provider "aws" {
  region = "us-east-1"
}

# Create an Elastic File System (EFS)
resource "aws_efs_file_system" "efs" {
  creation_token = "my-efs-lifecycle"
  encrypted      = true

  tags = {
    Name = "MyEFS"
  }
}

# Define the EFS File System Policy
data "aws_iam_policy_document" "efs_policy" {
  statement {
    sid    = "AllowSecureTransport"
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

resource "aws_efs_file_system_policy" "efs_policy" {
  file_system_id = aws_efs_file_system.efs.id
  policy         = data.aws_iam_policy_document.efs_policy.json
}

# IAM Role for DLM Lifecycle Policy
data "aws_iam_policy_document" "dlm_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["dlm.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "dlm_role" {
  name               = "dlm-lifecycle-role"
  assume_role_policy = data.aws_iam_policy_document.dlm_assume_role.json
}

# IAM Policy for DLM Role
data "aws_iam_policy_document" "dlm_policy" {
  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateSnapshot",
      "ec2:CreateSnapshots",
      "ec2:DeleteSnapshot",
      "ec2:DescribeInstances",
      "ec2:DescribeVolumes",
      "ec2:DescribeSnapshots",
    ]

    resources = ["*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["ec2:CreateTags"]
    resources = ["arn:aws:ec2:*::snapshot/*"]
  }
}

resource "aws_iam_role_policy" "dlm_policy" {
  name   = "dlm-lifecycle-policy"
  role   = aws_iam_role.dlm_role.id
  policy = data.aws_iam_policy_document.dlm_policy.json
}

# DLM Lifecycle Policy for managing snapshots
resource "aws_dlm_lifecycle_policy" "efs_snapshot_policy" {
  description        = "DLM policy for EFS snapshots"
  execution_role_arn = aws_iam_role.dlm_role.arn
  state              = "ENABLED"

  policy_details {
    resource_types = ["VOLUME"]

    schedule {
      name = "Daily Snapshots for EFS"

      create_rule {
        interval      = 24
        interval_unit = "HOURS"
        times         = ["00:00"]
      }

      retain_rule {
        count = 7
      }

      tags_to_add = {
        SnapshotCreator = "DLM"
      }

      copy_tags = false
    }

    target_tags = {
      Snapshot = "true"
    }
  }
}