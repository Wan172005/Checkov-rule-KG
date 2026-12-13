provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Firehose Backup
resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket-example"

  tags = {
    Name        = "FirehoseBackupBucket"
    Environment = "Production"
  }
}

# OpenSearch Serverless Collection
resource "aws_opensearchserverless_collection" "example" {
  name = "example-collection"
  type = "SEARCH"

  tags = {
    Name        = "OpenSearchCollection"
    Environment = "Production"
  }
}

# IAM Role for Firehose to interact with OpenSearch
data "aws_iam_policy_document" "firehose_opensearch_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_opensearch_role" {
  name               = "firehose-opensearch-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_opensearch_assume_role.json
}

resource "aws_iam_policy" "firehose_opensearch_policy" {
  name = "firehose-opensearch-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "es:DescribeDomain",
          "es:DescribeDomains",
          "es:DescribeDomainConfig",
          "es:ESHttpPost",
          "es:ESHttpPut"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_opensearch_attachment" {
  role       = aws_iam_role.firehose_opensearch_role.name
  policy_arn = aws_iam_policy.firehose_opensearch_policy.arn
}

# IAM Role for Firehose to interact with S3
data "aws_iam_policy_document" "firehose_s3_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_s3_role" {
  name               = "firehose-s3-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_s3_assume_role.json
}

resource "aws_iam_policy" "firehose_s3_policy" {
  name = "firehose-s3-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.firehose_backup.arn,
          "${aws_s3_bucket.firehose_backup.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_s3_attachment" {
  role       = aws_iam_role.firehose_s3_role.name
  policy_arn = aws_iam_policy.firehose_s3_policy.arn
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_to_opensearch" {
  name        = "firehose-to-opensearch"
  destination = "opensearchserverless"

  opensearchserverless_configuration {
    collection_endpoint = aws_opensearchserverless_collection.example.collection_endpoint
    index_name          = "example-index"
    role_arn            = aws_iam_role.firehose_opensearch_role.arn

    s3_configuration {
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      role_arn           = aws_iam_role.firehose_s3_role.arn
      buffering_size     = 5
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  tags = {
    Name        = "FirehoseToOpenSearch"
    Environment = "Production"
  }
}