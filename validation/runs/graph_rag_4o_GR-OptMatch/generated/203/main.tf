provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "msk_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "msk-vpc"
  }
}

# Get available availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create subnets in multiple availability zones
resource "aws_subnet" "msk_subnet" {
  count             = 3
  vpc_id            = aws_vpc.msk_vpc.id
  cidr_block        = cidrsubnet(aws_vpc.msk_vpc.cidr_block, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "msk-subnet-${count.index + 1}"
  }
}

# Create a security group for MSK
resource "aws_security_group" "msk_sg" {
  vpc_id = aws_vpc.msk_vpc.id
  tags = {
    Name = "msk-security-group"
  }
}

# Create a KMS key for encryption at rest
resource "aws_kms_key" "msk_kms" {
  description = "KMS key for MSK encryption at rest"
  tags = {
    Name = "msk-kms-key"
  }
}

# Create a CloudWatch Log Group for MSK broker logs
resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "msk-broker-logs"
  retention_in_days = 7
  tags = {
    Name = "msk-log-group"
  }
}

# Create an IAM role for MSK to write logs to CloudWatch
data "aws_iam_policy_document" "msk_assume_role_policy" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["kafka.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "msk_logging_role" {
  name               = "msk-logging-role"
  assume_role_policy = data.aws_iam_policy_document.msk_assume_role_policy.json
  tags = {
    Name = "msk-logging-role"
  }
}

resource "aws_iam_policy" "msk_logging_policy" {
  name        = "msk-logging-policy"
  description = "Policy to allow MSK to write logs to CloudWatch"
  policy      = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Resource = ["${aws_cloudwatch_log_group.msk_log_group.arn}:*"]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "msk_logging_role_attachment" {
  role       = aws_iam_role.msk_logging_role.name
  policy_arn = aws_iam_policy.msk_logging_policy.arn
}

# Create the MSK cluster
resource "aws_msk_cluster" "msk_cluster" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "3.2.0"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      for subnet in aws_subnet.msk_subnet : subnet.id
    ]
    security_groups = [aws_security_group.msk_sg.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_kms.arn
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_log_group.name
      }
    }
  }

  tags = {
    Environment = "production"
    Application = "msk-cluster"
  }
}

output "msk_zookeeper_connect_string" {
  description = "Zookeeper connection string for the MSK cluster"
  value       = aws_msk_cluster.msk_cluster.zookeeper_connect_string
}

output "msk_bootstrap_brokers_tls" {
  description = "TLS connection string for the MSK cluster"
  value       = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls
}