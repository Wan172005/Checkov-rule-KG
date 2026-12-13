provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "main_bucket" {
  bucket = "my-main-bucket-123456"
  acl    = "private"

  logging {
    target_bucket = aws_s3_bucket.log_bucket.bucket
    target_prefix = "logs/"
  }

  versioning {
    enabled = true
  }
}

resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket-123456"
  acl    = "private"
}

resource "aws_iam_role" "s3_logging_role" {
  name = "s3_logging_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "s3_logging_policy" {
  name   = "s3_logging_policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.log_bucket.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_logging_policy" {
  role       = aws_iam_role.s3_logging_role.name
  policy_arn = aws_iam_policy.s3_logging_policy.arn
}