provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "msk_role" {
  name = "msk_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "kafka.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "msk_policy" {
  name = "msk_policy"
  role = aws_iam_role.msk_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "s3:PutObject",
          "firehose:PutRecord"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_msk_cluster" "example" {
  cluster_name           = "example-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"

    ebs_volume_size = 100

    client_subnets = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1", "subnet-0123456789abcdef2"]
    security_groups = ["sg-0123456789abcdef0"]

    storage_info {
      ebs_storage_info {
        volumes_per_broker = 1
      }
    }
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.example.arn
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster   = true
    }
  }

  monitoring {
    enhanced_monitoring = "PER_BROKER"
  }

  open_monitoring {
    prometheus {
      enabled_in_vpc = true
      iam_role_arn  = aws_iam_role.msk_role.arn
    }
  }
}

resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "/aws/msk/example-cluster"
}

resource "aws_s3_bucket" "msk_bucket" {
  bucket = "msk-delivery-bucket"
}

resource "aws_kinesis_firehose_delivery_stream" "msk_firehose" {
  name        = "msk-firehose-stream"
  destination = "s3"

  s3_configuration {
    bucket_arn         = aws_s3_bucket.msk_bucket.arn
    buffering_interval  = 300
    buffering_size     = 5
    compression_format = "UNCOMPRESSED"
  }
}

resource "aws_kms_key" "example" {
  description = "KMS Key for MSK Encryption"
}