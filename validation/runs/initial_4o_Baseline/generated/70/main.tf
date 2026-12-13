provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_delivery_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_delivery_policy"
  description = "IAM policy for Kinesis Firehose to access S3"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.firehose_bucket.arn,
          "${aws_s3_bucket.firehose_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = "logs:CreateLogStream"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = "logs:PutLogEvents"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "my-firehose-bucket-123456"
}

resource "aws_kinesis_firehose_delivery_stream" "firehose" {
  name        = "my-delivery-stream"
  destination = "s3"

  s3_configuration {
    bucket_arn         = aws_s3_bucket.firehose_bucket.arn
    buffering_interval  = 300
    buffering_size     = 5
    compression_format = "UNCOMPRESSED"
    role_arn          = aws_iam_role.firehose_role.arn
  }
}