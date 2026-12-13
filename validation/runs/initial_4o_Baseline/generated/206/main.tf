provider "aws" {
  region = "us-west-2"
}

resource "aws_msk_cluster" "example" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "2.8.0"
  number_of_brokers      = 3

  tags = {
    Environment = "Production"
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.example.arn
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      aws_subnet.example_subnet.id,
      aws_subnet.example_subnet2.id
    ]

    scaling_configuration {
      min_size     = 3
      max_size     = 6
      desired_size = 3
    }

    security_groups = [aws_security_group.example_sg.id]
  }
}

resource "aws_kms_key" "example" {
  description = "KMS key for MSK encryption at rest"
}

resource "aws_security_group" "example_sg" {
  name        = "example-msk-sg"
  description = "Security group for MSK cluster"

  ingress {
    from_port   = 9092
    to_port     = 9092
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

resource "aws_subnet" "example_subnet" {
  vpc_id     = aws_vpc.example_vpc.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_subnet" "example_subnet2" {
  vpc_id     = aws_vpc.example_vpc.id
  cidr_block = "10.0.2.0/24"
}

resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
}