provider "aws" {
  region = "us-east-2"
}

resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "example_subnet" {
  count             = 2
  vpc_id            = aws_vpc.example_vpc.id
  cidr_block        = cidrsubnet(aws_vpc.example_vpc.cidr_block, 8, count.index)
  availability_zone = element(["us-east-2a", "us-east-2b"], count.index)
  tags = {
    Name = "example-subnet-${count.index}"
  }
}

resource "aws_security_group" "example_sg" {
  name_prefix = "example-sg-"
  vpc_id      = aws_vpc.example_vpc.id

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

  tags = {
    Name = "example-sg"
  }
}

resource "aws_msk_serverless_cluster" "example" {
  cluster_name = "example-serverless-cluster"

  vpc_config {
    subnet_ids         = aws_subnet.example_subnet[*].id
    security_group_ids = [aws_security_group.example_sg.id]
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
    Project     = "ServerlessMSK"
  }
}