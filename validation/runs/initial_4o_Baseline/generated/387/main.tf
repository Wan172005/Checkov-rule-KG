provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_glacier_vault" "my_glacier_vault" {
  name        = "my-glacier-vault"
  account_id = data.aws_caller_identity.current.account_id
}

data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "glacier_notification_topic" {
  name = "glacier-retrieval-notification"
}

resource "aws_s3_glacier_vault_notifications" "vault_notification" {
  vault_name = aws_s3_glacier_vault.my_glacier_vault.name
  sns_topic  = aws_sns_topic.glacier_notification_topic.arn

  events = [
    "ArchiveRetrievalCompleted"
  ]
}

resource "aws_iam_role" "sns_publish_role" {
  name               = "sns_publish_role"
  assume_role_policy = data.aws_iam_policy_document.sns_assume_policy.json
}

data "aws_iam_policy_document" "sns_assume_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["glacier.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "sns_publish_policy" {
  name        = "sns_publish_policy"
  description = "Policy to allow Glacier to publish notifications to SNS"
  policy      = data.aws_iam_policy_document.sns_publish_policy_doc.json
}

data "aws_iam_policy_document" "sns_publish_policy_doc" {
  statement {
    actions = ["sns:Publish"]
    resources = [
      aws_sns_topic.glacier_notification_topic.arn
    ]
  }
}

resource "aws_iam_role_policy_attachment" "attach_sns_publish_policy" {
  role       = aws_iam_role.sns_publish_role.name
  policy_arn = aws_iam_policy.sns_publish_policy.arn
}