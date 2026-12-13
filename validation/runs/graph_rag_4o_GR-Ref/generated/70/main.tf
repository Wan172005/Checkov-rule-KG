provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for the Firehose destination
resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "my-firehose-destination-bucket"

  tags = {
    Name        = "FirehoseBucket"
    Environment = "Production"
  }
}

# IAM Role for Kinesis Firehose
data "aws_iam_policy_document" "firehose_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_delivery_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json

  tags = {
    Name = "FirehoseRole"
  }
}

# Attach policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_policy" "firehose_s3_policy" {
  name        = "firehose_s3_access_policy"
  description = "Policy to allow Firehose to write to S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.firehose_bucket.arn,
          "${aws_s3_bucket.firehose_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_s3_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_s3_policy.arn
  role       = aws_iam_role.firehose_role.name
}

# Create the Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "my-firehose-stream"
  destination = "extended_s3"

  extended_s3_configuration {
    bucket_arn         = aws_s3_bucket.firehose_bucket.arn
    role_arn           = aws_iam_role.firehose_role.arn
    buffering_size     = 5
    buffering_interval = 300
    compression_format = "GZIP"
    prefix             = "firehose-data/"
  }

  tags = {
    Name        = "FirehoseStream"
    Environment = "Production"
  }
}