provider "aws" {
  region = "us-east-1"
}

resource "aws_msk_cluster" "my_msk_cluster" {
  cluster_name                = "my-msk-cluster"
  kafka_version               = "2.8.1"
  number_of_broker_nodes      = 2

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = ["subnet-12345678", "subnet-87654321"]
    security_groups = ["sg-12345678"]

    storage_info {
      ebs_storage_info {
        volume_size = 1000
      }
    }
  }

  enhanced_monitoring = "PER_TOPIC_PER_PARTITION"

  tags = {
    Name = "MyMSKCluster"
  }
}

resource "aws_iam_role" "msk_role" {
  name               = "msk-broker-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kafka.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "msk_policy" {
  name   = "msk-broker-policy"
  role   = aws_iam_role.msk_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kafka:CreateTopic",
          "kafka:DeleteTopic",
          "kafka:DescribeCluster",
          "kafka:ListTopics",
        ]
        Effect = "Allow"
        Resource = "*"
      }
    ]
  })
}