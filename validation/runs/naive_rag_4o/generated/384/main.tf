provider "aws" {
  region = "us-east-1"
}

resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-sns-topic"
}

data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadOnlyAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:us-east-1:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

data "aws_caller_identity" "current" {}

resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultSetup"
  }
}