provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "msk_firehose_role" {
  name               = "msk-firehose-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "firehose.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "msk_firehose_policy" {
  name        = "msk-firehose-policy"
  description = "Policy for MSK Firehose access"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "kinesis:DescribeStream",
        "kinesis:GetShardIterator",
        "kinesis:GetRecords",
        "kinesis:ListShards"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:AbortMultipartUpload",
        "s3:GetBucketLocation",
        "s3:ListBucket"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "msk_firehose_policy_attachment" {
  role       = aws_iam_role.msk_firehose_role.name
  policy_arn = aws_iam_policy.msk_firehose_policy.arn
}

resource "aws_s3_bucket" "msk_logs_bucket" {
  bucket = "msk-logs-bucket-${random_string.suffix.id}"
}

resource "random_string" "suffix" {
  length  = 8
  special = false
}

resource "aws_kinesis_firehose_delivery_stream" "msk_logs_firehose" {
  name        = "msk-logs-firehose"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.msk_firehose_role.arn
    bucket_arn = aws_s3_bucket.msk_logs_bucket.arn
    prefix     = "msk-logs/"
  }
}

resource "aws_msk_cluster" "example_msk_cluster" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type   = "kafka.m5.large"
    client_subnets  = ["subnet-12345678", "subnet-23456789"] # Replace with actual subnet IDs
    security_groups = ["sg-12345678"] # Replace with actual security group ID
  }

  logging_info {
    broker_logs {
      firehose {
        enabled          = true
        delivery_stream  = aws_kinesis_firehose_delivery_stream.msk_logs_firehose.name
      }
    }
  }

  client_authentication {
    sasl {
      scram {
        enabled = true
      }
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  tags = {
    Environment = "Production"
  }
}