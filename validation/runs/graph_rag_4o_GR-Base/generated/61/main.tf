provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for backup
resource "aws_s3_bucket" "backup_bucket" {
  bucket = "firehose-backup-bucket"
}

resource "aws_s3_bucket_acl" "backup_bucket_acl" {
  bucket = aws_s3_bucket.backup_bucket.id
  acl    = "private"
}

# IAM Role for Firehose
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

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_elasticsearch_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

# Elasticsearch destination configuration
resource "aws_kinesis_firehose_delivery_stream" "elasticsearch_stream" {
  name        = "terraform-kinesis-firehose-elasticsearch-stream"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn        = aws_iam_role.firehose_role.arn
    domain_arn      = "arn:aws:es:us-east-1:123456789012:domain/my-elasticsearch-domain" # Replace with your Elasticsearch domain ARN
    index_name      = "my-index"
    type_name       = "_doc"
    buffering_hints {
      size_in_mbs = 5
      interval_in_seconds = 300
    }
    s3_backup_mode = "AllDocuments"
    s3_configuration {
      role_arn   = aws_iam_role.firehose_role.arn
      bucket_arn = aws_s3_bucket.backup_bucket.arn
    }
  }
}

# IAM Policy for Firehose to access Elasticsearch and S3
data "aws_iam_policy_document" "firehose_policy" {
  statement {
    effect = "Allow"
    actions = [
      "es:ESHttpPost",
      "es:ESHttpPut",
      "es:ESHttpGet"
    ]
    resources = [
      "arn:aws:es:us-east-1:123456789012:domain/my-elasticsearch-domain/*" # Replace with your Elasticsearch domain ARN
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket"
    ]
    resources = [
      aws_s3_bucket.backup_bucket.arn,
      "${aws_s3_bucket.backup_bucket.arn}/*"
    ]
  }
}

resource "aws_iam_policy" "firehose_policy" {
  name   = "firehose_elasticsearch_policy"
  policy = data.aws_iam_policy_document.firehose_policy.json
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}