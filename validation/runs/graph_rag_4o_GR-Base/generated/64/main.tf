provider "aws" {
  region = "us-east-1"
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
  name               = "firehose_opensearch_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_opensearch_policy"
  description = "Policy for Firehose to access OpenSearch Serverless"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "es:ESHttpPut",
          "es:ESHttpPost"
        ]
        Resource = "arn:aws:es:us-east-1:123456789012:collection/my-opensearch-collection/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

# OpenSearch Serverless Collection
resource "aws_opensearchserverless_collection" "opensearch_collection" {
  name        = "my-opensearch-collection"
  type        = "SEARCH"
  description = "Collection for Firehose data delivery"
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "opensearch_stream" {
  name        = "terraform-kinesis-firehose-opensearch-stream"
  destination = "opensearchserverless"

  opensearch_serverless_configuration {
    role_arn          = aws_iam_role.firehose_role.arn
    collection_endpoint = aws_opensearchserverless_collection.opensearch_collection.collection_endpoint
    index_name        = "firehose-index"
  }
}