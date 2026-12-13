provider "aws" {
  region = "us-east-1"
}

resource "aws_msk_cluster" "my_cluster" {
  cluster_name = "my-serverless-cluster"
  
  kafka_version = "2.8.2"

  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = ["subnet-12345678", "subnet-87654321", "subnet-11223344"]
    security_groups = [aws_security_group.msk_sg.id]
  }
  
  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
    }
  }

  enhanced_monitoring = "PER_BROKER"
}

resource "aws_security_group" "msk_sg" {
  name        = "msk_security_group"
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

output "cluster_arn" {
  value = aws_msk_cluster.my_cluster.arn
}