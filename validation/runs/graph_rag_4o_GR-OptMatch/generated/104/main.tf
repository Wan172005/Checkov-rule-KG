provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my_bucket"
}

data "aws_iam_policy_document" "deny_specific_ip" {
  statement {
    sid = "DenyAccessFromSpecificIP" # Identifier for the statement

    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.my_bucket.arn,
      "${aws_s3_bucket.my_bucket.arn}/*"
    ]

    condition {
      test     = "IpAddress"
      variable = "aws:SourceIp"
      values   = ["203.0.113.0/24"] # Replace with the specific IP or CIDR block to deny
    }
  }

  version = "2012-10-17" # Policy version
}

resource "aws_s3_bucket_policy" "deny_ip_policy" {
  bucket = aws_s3_bucket.my_bucket.id
  policy = jsonencode(data.aws_iam_policy_document.deny_specific_ip.json)
}