provider "aws" {
  region = "us-east-1"
}

# IAM Policy for Firehose to assume the role
data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for Firehose
resource "aws_iam_role" "firehose_role" {
  name               = "firehose_splunk_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

# IAM Policy for Firehose to access Splunk
resource "aws_iam_policy" "firehose_splunk_policy" {
  name        = "firehose_splunk_policy"
  description = "Policy for Firehose to deliver data to Splunk"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "firehose:PutRecord",
          "firehose:PutRecordBatch"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the Firehose role
resource "aws_iam_role_policy_attachment" "firehose_splunk_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_splunk_policy.arn
}

# Kinesis Firehose Delivery Stream with Splunk destination
resource "aws_kinesis_firehose_delivery_stream" "splunk_stream" {
  name        = "terraform-kinesis-firehose-splunk-stream"
  destination = "splunk"

  splunk_configuration {
    hec_endpoint        = "https://splunk-hec-endpoint.example.com" # Replace with your Splunk HEC endpoint
    hec_endpoint_type   = "Raw"
    hec_token           = "your-splunk-hec-token" # Replace with your Splunk HEC token
    retry_duration      = 300
    s3_backup_mode      = "FailedEventsOnly"

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = "/aws/kinesisfirehose/splunk"
      log_stream_name = "splunk-delivery-stream"
    }
  }
}

# S3 Bucket for backup (optional, used for failed events)
resource "aws_s3_bucket" "backup_bucket" {
  bucket = "tf-splunk-backup-bucket"
}

resource "aws_s3_bucket_acl" "backup_bucket_acl" {
  bucket = aws_s3_bucket.backup_bucket.id
  acl    = "private"
}