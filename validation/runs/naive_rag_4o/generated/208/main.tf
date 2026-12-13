provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "example" {
  count             = 2
  vpc_id            = aws_vpc.example.id
  cidr_block        = cidrsubnet(aws_vpc.example.cidr_block, 8, count.index)
  availability_zone = element(["us-east-1a", "us-east-1b"], count.index)
  tags = {
    Name = "example-subnet-${count.index}"
  }
}

resource "aws_security_group" "example" {
  name_prefix = "example-sg-"
  vpc_id      = aws_vpc.example.id

  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "example-security-group"
  }
}

resource "aws_msk_serverless_cluster" "example" {
  cluster_name = "example-serverless-cluster"

  vpc_config {
    subnet_ids         = aws_subnet.example[*].id
    security_group_ids = [aws_security_group.example.id]
  }

  client_authentication {
    sasl {
      iam {
        enabled = true
      }
    }
  }

  tags = {
    Environment = "Production"
    Project     = "MSK-Serverless"
  }
}

resource "aws_iam_role" "msk_iam_role" {
  name = "msk-iam-role"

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

  tags = {
    Name = "msk-iam-role"
  }
}

resource "aws_iam_policy" "msk_iam_policy" {
  name        = "msk-iam-policy"
  description = "Policy for MSK SASL/IAM authentication"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "kafka-cluster:Connect",
          "kafka-cluster:DescribeCluster",
          "kafka-cluster:DescribeClusterV2",
          "kafka-cluster:DescribeConfiguration",
          "kafka-cluster:DescribeConfigurationRevision",
          "kafka-cluster:DescribeNode",
          "kafka-cluster:DescribeTopic",
          "kafka-cluster:ListClusters",
          "kafka-cluster:ListClustersV2",
          "kafka-cluster:ListNodes",
          "kafka-cluster:ListTopics"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "msk-iam-policy"
  }
}

resource "aws_iam_role_policy_attachment" "msk_iam_role_attachment" {
  role       = aws_iam_role.msk_iam_role.name
  policy_arn = aws_iam_policy.msk_iam_policy.arn
}