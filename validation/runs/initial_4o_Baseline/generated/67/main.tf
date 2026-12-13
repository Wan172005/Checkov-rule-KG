provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_security_group" "firehose_sg" {
  vpc_id = aws_vpc.example.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "FirehosePolicy"
  description = "Firehose delivery policy to allow access to OpenSearch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "es:ESHttpPut",
          "es:ESHttpPost",
          "es:ESHttpGet"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = "logs:PutLogEvents"
        Effect = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_elasticsearch_domain" "example" {
  domain_name = "example-domain"

  elasticsearch_cluster_config {
    instance_type = "t2.small.elasticsearch"
    instance_count = 1
  }

  node_to_node_encryption_options {
    enabled = true
  }

  access_policies = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
      Action = "es:*"
      Resource = "*"
    }]
  })
}

resource "aws_kinesis_firehose_delivery_stream" "example" {
  name        = "example-firehose"
  destination = "elasticsearch"

  elasticsearch_destination_configuration {
    domain_arn = aws_elasticsearch_domain.example.arn
    index_type = "example-type"
    index_name = "example-index"

    role_arn = aws_iam_role.firehose_role.arn

    buffering_hints {
      interval_in_seconds = 300
      size_in_mb         = 5
    }

    s3_backup_mode = "AllDocuments"

    s3_configuration {
      bucket_arn = "arn:aws:s3:::your-s3-bucket"
      role_arn   = aws_iam_role.firehose_role.arn
    }
  }

  depends_on = [aws_iam_role_policy_attachment.firehose_attachment]
}