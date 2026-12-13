terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example" {
  bucket = "my_unique_bucket_name"
  acl    = "private"

  tags = {
    Name        = "MyUniqueBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_policy" "example_policy" {
  bucket = aws_s3_bucket.example.id
  policy = data.aws_iam_policy_document.example_policy.json
}

data "aws_iam_policy_document" "example_policy" {
  statement {
    principals {
      type        = "AWS"
      identifiers = ["*"] # Grants access to all principals
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.example.arn}/*" # Applies to all objects in the bucket
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:Referer"
      values   = ["https://example.com"] # Replace with your desired Referer value
    }
  }
}

resource "aws_s3_bucket_acl" "example_acl" {
  bucket = aws_s3_bucket.example.id
  acl    = "private"
}