provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_delivery_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_delivery_policy"
  description = "Policy for Kinesis Firehose to write to OpenSearch Serverless"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "es:IndexDocument",
          "es:BulkIndexDocuments"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_opensearchserverless_domain" "example" {
  domain_name = "example-opensearch-domain"

  cluster_config {
    instance_type = "t3.small.search"
  }
}

resource "aws_kinesis_firehose_delivery_stream" "example" {
  name        = "example-firehose-stream"
  destination = "opensearch_serverless"

  opensearch_serverless {
    domain_endpoint = aws_opensearchserverless_domain.example.endpoint
    index_name      = "example-index"
    role_arn        = aws_iam_role.firehose_role.arn
  }

  depends_on = [aws_iam_role_policy_attachment.firehose_policy_attachment]
}