provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "firehose_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "firehose_subnet" {
  vpc_id            = aws_vpc.firehose_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_security_group" "firehose_sg" {
  vpc_id = aws_vpc.firehose_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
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
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_role_policy" "firehose_policy" {
  name   = "firehose_policy"
  role   = aws_iam_role.firehose_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "es:ESHttpPut",
          "es:ESHttpPost",
          "es:ESHttpGet",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action   = "logs:PutLogEvents"
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action   = "cloudwatch:PutMetricData"
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_elasticsearch_domain" "firehose_domain" {
  domain_name = "firehose-es-domain"

  elasticsearch_version = "7.10"

  cluster_config {
    instance_type = "t2.small.elasticsearch"
  }

  access_policies = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = "es:*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name = "firehose-to-elasticsearch"

  destination = "elasticsearch"

  elasticsearch_destination_configuration {
    role_arn = aws_iam_role.firehose_role.arn
    index_name = "firehose-index"
    type_name  = "doc"
    endpoint   = aws_elasticsearch_domain.firehose_domain.endpoint
    index_rotation_period = "NoRotation"

    cloudwatch_logging_options {
      enabled = true
      log_group_name = "firehose-logs"
      log_stream_name = "elasticsearch-destination"
    }

    buffering_hints {
      size_in_mBs = 5
      interval_in_seconds = 300
    }
  }

  vpc_configuration {
    vpc_id             = aws_vpc.firehose_vpc.id
    subnet_ids        = [aws_subnet.firehose_subnet.id]
    prefix_list_ids   = []
  }
}