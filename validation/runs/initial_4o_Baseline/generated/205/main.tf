provider "aws" {
  region = "us-east-1"
}

resource "aws_msk_cluster" "example" {
  cluster_name = "example-msk-cluster"
  kafka_version = "2.8.1"

  number_of_broker_nodes {
    broker_node_group_info {
      instance_type = "kafka.m5.large"
      client_subnets = ["subnet-0123456789abcdef0", "subnet-0abcdef1234567890"]
      ebs_volume_size = 100
      security_groups = ["sg-0123456789abcdef0"]
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster = true
    }
  }

  logging_info {
    loggers {
      firehose {
        enabled = true
        firehose_arn = aws_kinesis_firehose_delivery_stream.example.arn
      }
    }
  }
}

resource "aws_kinesis_firehose_delivery_stream" "example" {
  name        = "example-firehose"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn        = aws_s3_bucket.example.arn
    buffering_interval = 300
    compression_format = "UNCOMPRESSED"
  }
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_iam_policy_attachment" "firehose_policy" {
  name       = "firehose-policy-attachment"
  roles      = [aws_iam_role.firehose_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSFirehoseFullAccess"
}

resource "aws_s3_bucket" "example" {
  bucket = "example-firehose-bucket-2023"
}