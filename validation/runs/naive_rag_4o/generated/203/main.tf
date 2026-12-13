provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "msk_logging_role" {
  name               = "msk-cloudwatch-logging-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "kafka.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "msk_logging_policy" {
  name        = "msk-cloudwatch-logging-policy"
  description = "Policy to allow MSK to write logs to CloudWatch Log Group"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:us-east-1:*:*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "msk_logging_policy_attachment" {
  role       = aws_iam_role.msk_logging_role.name
  policy_arn = aws_iam_policy.msk_logging_policy.arn
}

resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "msk-log-group"

  tags = {
    Environment = "production"
    Application = "msk-cluster"
  }
}

resource "aws_msk_cluster" "example" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3
  broker_node_group_info {
    instance_type   = "kafka.m5.large"
    client_subnets  = ["subnet-12345678", "subnet-23456789"] # Replace with your subnet IDs
    security_groups = ["sg-12345678"] # Replace with your security group ID
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_log_group.name
      }
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  client_authentication {
    sasl {
      scram {
        enabled = true
      }
    }
  }
}