provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "msk_sg" {
  name        = "msk_security_group"
  description = "Allow access to MSK brokers"
  vpc_id     = "vpc-xxxxxxxx"  # Replace with your VPC ID

  ingress {
    from_port   = 9092
    to_port     = 9092
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Adjust CIDR as necessary
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_msk_cluster" "msk_cluster" {
  cluster_name  = "my-serverless-msk"
  kafka_version = "2.8.0"

  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"

    client_subnets = [
      "subnet-xxxxxxxx", # Replace with your subnet IDs
      "subnet-yyyyyyyy",
      "subnet-zzzzzzzz"
    ]

    security_groups = [aws_security_group.msk_sg.id]
  }

  configurations {
    arn = aws_msk_configuration.my_configuration.arn
    revision = aws_msk_configuration.my_configuration.latest_revision
  }
}

resource "aws_msk_configuration" "my_configuration" {
  name = "my-msk-configuration"

  kafka_versions = ["2.8.0"]

  server_properties = <<EOF
auto.create.topics.enable = true
EOF
}