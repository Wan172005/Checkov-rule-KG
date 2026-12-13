provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# IAM Policy Document for Glacier to publish to SNS Topic
data "aws_iam_policy_document" "glacier_sns_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["glacier.amazonaws.com"]
    }

    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.glacier_notifications.arn]
  }
}

# IAM Role for Glacier to use the SNS Topic
resource "aws_iam_role" "glacier_sns_role" {
  name               = "glacier-sns-role"
  assume_role_policy = data.aws_iam_policy_document.glacier_sns_policy.json
}

# Create the Glacier Vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultNotifications"
  }
}