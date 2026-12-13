provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_delivery_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_policy"
  description = "Policy for Kinesis Firehose to deliver data to Splunk"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = "splunk:PutData"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_kinesis_firehose_delivery_stream" "splunk_stream" {
  name          = "my-splunk-firehose"
  destination   = "splunk"

  splunk_configuration {
    hec_endpoint          = "https://your-splunk-instance:8088/services/collector"
    hec_token             = var.hec_token
    retry_duration        = 300
    buffering_interval    = 300
    compression_format    = "GZIP"
    this_is_a_heavy_use   = false
  }

  role_arn = aws_iam_role.firehose_role.arn
}

variable "hec_token" {
  description = "Splunk HEC token"
  type        = string
  default     = "your_hec_token_here"
}