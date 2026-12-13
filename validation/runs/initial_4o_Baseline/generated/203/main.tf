provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "msk_role" {
  name = "msk_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "kafka.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_policy" "msk_logging_policy" {
  name        = "msk_logging_policy"
  description = "Policy for MSK cluster to use CloudWatch Logs."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_logging_policy" {
  policy_arn = aws_iam_policy.msk_logging_policy.arn
  role       = aws_iam_role.msk_role.name
}

resource "aws_msk_cluster" "example" {
  cluster_name    = "example-cluster"
  kafka_version   = "2.8.0"
  number_of_broker_nodes = 3

  enhanced_monitoring = "PER_TOPIC_PER_PARTITION"

  logging_info {
    broker_logs {
      cloudwatch {
        log_group = "msk-log-group"
        log_level = "INFO"
      }
    }
  }

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = ["subnet-12345678", "subnet-23456789"]
    security_groups = ["sg-12345678"]

    storage_info {
      ebs_storage_info {
        volume_size = 1000
      }
    }
  }

  tags = {
    Name = "MSK Cluster"
  }
}