# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket with a unique name
resource "aws_s3_bucket" "my_bucket" {
  bucket = "my_unique_bucket_name"

  tags = {
    Name        = "My Unique Bucket"
    Environment = "Production"
  }
}

# Apply a public-read ACL to the bucket
resource "aws_s3_bucket_acl" "my_bucket_acl" {
  bucket = aws_s3_bucket.my_bucket.id
  acl    = "public-read"
}

# Define the bucket policy to allow s3:GetObject with a Referer condition
data "aws_iam_policy_document" "my_bucket_policy" {
  statement {
    sid       = "AllowGetObjectWithRefererCondition"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = [
      "${aws_s3_bucket.my_bucket.arn}/*"
    ]

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:Referer"
      values   = ["https://example.com"]
    }
  }
}

# Attach the bucket policy to the S3 bucket
resource "aws_s3_bucket_policy" "my_bucket_policy" {
  bucket = aws_s3_bucket.my_bucket.id
  policy = data.aws_iam_policy_document.my_bucket_policy.json
}