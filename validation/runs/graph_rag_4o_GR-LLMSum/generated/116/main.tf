provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my_unique_bucket_name"

  tags = {
    Name        = "My Unique Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "my_bucket_acl" {
  bucket = aws_s3_bucket.my_bucket.id
  acl    = "private"
}

data "aws_iam_policy_document" "bucket_policy" {
  statement {
    principals {
      type        = "AWS"
      identifiers = ["*"] # Grant access to all principals
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.my_bucket.arn}/*" # Apply policy to all objects in the bucket
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:Referer"
      values   = ["https://example.com"] # Specify the allowed Referer header value
    }
  }
}

resource "aws_s3_bucket_policy" "my_bucket_policy" {
  bucket = aws_s3_bucket.my_bucket.id
  policy = data.aws_iam_policy_document.bucket_policy.json
}