provider "aws" {
  region = "us-east-1"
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

resource "aws_iam_role" "firehose" {
  name               = "firehose_delivery_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json

  inline_policy {
    name = "firehose_permissions"

    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = [
            "s3:PutObject",
            "s3:GetBucketLocation",
            "s3:ListBucket"
          ]
          Resource = [
            aws_s3_bucket.firehose_bucket.arn,
            "${aws_s3_bucket.firehose_bucket.arn}/*"
          ]
        },
        {
          Effect   = "Allow"
          Action   = [
            "es:ESHttpPost",
            "es:ESHttpPut",
            "es:ESHttpGet"
          ]
          Resource = "arn:aws:es:us-east-1:123456789012:domain/my-elasticsearch-domain/*"
        }
      ]
    })
  }
}

# S3 Bucket for Backup
resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "firehose-backup-bucket-example"

  tags = {
    Name        = "FirehoseBackupBucket"
    Environment = "Dev"
  }
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "firehose-to-elasticsearch"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn            = aws_iam_role.firehose.arn
    domain_arn          = "arn:aws:es:us-east-1:123456789012:domain/my-elasticsearch-domain"
    index_name          = "my-index"
    type_name           = "my-type"
    buffering_size      = 5
    buffering_interval  = 300
    retry_duration      = 300
    s3_backup_mode      = "AllDocuments"

    s3_configuration {
      role_arn           = aws_iam_role.firehose.arn
      bucket_arn         = aws_s3_bucket.firehose_bucket.arn
      buffering_size     = 5
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  tags = {
    Environment = "Dev"
    Name        = "FirehoseToElasticsearch"
  }
}