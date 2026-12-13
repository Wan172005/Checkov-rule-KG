provider "aws" {
  region = "us-east-1"
}

resource "aws_opensearch_domain" "opensearch_domain" {
  domain_name = "example-opensearch-domain"

  cluster_config {
    instance_type = "m6g.large.search"
  }

  ebs_options {
    ebs_enabled = true
    volume_size = 10
    volume_type = "gp2"
  }

  node_to_node_encryption {
    enabled = true
  }

  encryption_at_rest {
    enabled = true
  }
}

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
  description = "Policy for Firehose to access OpenSearch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "es:ESHttpPut",
          "es:ESHttpPost"
        ]
        Resource = "${aws_opensearch_domain.opensearch_domain.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "opensearch_stream" {
  name        = "terraform-kinesis-firehose-opensearch-stream"
  destination = "opensearch"

  opensearch_configuration {
    role_arn        = aws_iam_role.firehose_role.arn
    domain_arn      = aws_opensearch_domain.opensearch_domain.arn
    index_name      = "example-index"
    type_name       = "_doc"
    buffering_hints {
      interval_in_seconds = 300
      size_in_mbs         = 5
    }
    retry_options {
      duration_in_seconds = 300
    }
    s3_backup_mode = "FailedDocumentsOnly"
    s3_configuration {
      role_arn   = aws_iam_role.firehose_role.arn
      bucket_arn = aws_s3_bucket.bucket.arn
    }
  }
}

resource "aws_s3_bucket" "bucket" {
  bucket = "firehose-backup-bucket"
}

resource "aws_s3_bucket_acl" "bucket_acl" {
  bucket = aws_s3_bucket.bucket.id
  acl    = "private"
}