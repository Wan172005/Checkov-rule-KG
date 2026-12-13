provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_splunk_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "firehose.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_splunk_policy"
  description = "Policy for Kinesis Firehose to access Splunk and other AWS resources"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket",
        "logs:PutLogEvents",
        "logs:CreateLogStream",
        "logs:CreateLogGroup"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "splunk_firehose" {
  name        = "splunk-delivery-stream"
  destination = "splunk"

  splunk_configuration {
    hec_endpoint        = "https://splunk-hec-endpoint.example.com"
    hec_endpoint_type   = "Raw"
    hec_token           = "your-splunk-hec-token"
    retry_duration      = 300
    s3_backup_mode      = "FailedEventsOnly"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      prefix             = "splunk-backup/"
      buffering_interval = 300
      buffering_size     = 5
      compression_format = "GZIP"
    }
  }
}

resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-splunk-backup-bucket"
}

output "firehose_delivery_stream_name" {
  value = aws_kinesis_firehose_delivery_stream.splunk_firehose.name
}