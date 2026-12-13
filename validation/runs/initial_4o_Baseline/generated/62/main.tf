provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_role"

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
  name = "firehose_access_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "es:Bulk",
        "es:CreateIndex",
        "es:DescribeIndices",
        "es:Index",
        "es:UpdateIndex",
        "es:DeleteIndex"
      ]
      Effect = "Allow"
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attach" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "my_firehose" {
  name        = "my-firehose-stream"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn         = aws_iam_role.firehose_role.arn
    domain_arn      = "arn:aws:es:us-west-2:123456789012:domain/my-opensearch-domain"
    index_name      = "my-index"
    type_name       = "_doc"
    buffering_interval = 300
    buffering_size  = 5

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = "my-firehose-logs"
      log_stream_name = "firehose"
    }
  }
}