provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for Firehose backup
resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket-example"

  tags = {
    Name        = "FirehoseBackupBucket"
    Environment = "Dev"
  }
}

# Create an OpenSearch Serverless encryption security policy
resource "aws_opensearchserverless_security_policy" "encryption_policy" {
  name = "example-encryption-policy"
  type = "encryption"
  policy = jsonencode({
    "Rules" = [
      {
        "Resource" = [
          "collection/example-collection"
        ],
        "ResourceType" = "collection"
      }
    ],
    "AWSOwnedKey" = true
  })
}

# Create an OpenSearch Serverless collection
resource "aws_opensearchserverless_collection" "example_collection" {
  name = "example-collection"

  depends_on = [aws_opensearchserverless_security_policy.encryption_policy]
}

# Create an IAM role for Firehose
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
  name               = "firehose-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json
}

# Attach inline policies to the IAM role
resource "aws_iam_role_policy" "firehose_policy" {
  name = "firehose-policy"
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.firehose_backup.arn,
          "${aws_s3_bucket.firehose_backup.arn}/*"
        ]
      },
      {
        Action = [
          "aoss:APIAccessAll"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

# Create the Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "example-firehose-stream"
  destination = "opensearchserverless"

  opensearchserverless_configuration {
    collection_endpoint = aws_opensearchserverless_collection.example_collection.collection_endpoint
    role_arn            = aws_iam_role.firehose_role.arn
    index_name          = "example-index"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_size     = 10
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  tags = {
    Name        = "FirehoseStream"
    Environment = "Dev"
  }
}