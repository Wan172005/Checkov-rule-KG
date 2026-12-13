provider "aws" {
  region = "us-east-1"
}

# Example VPC and Subnet IDs (replace with actual IDs)
data "aws_vpc" "example" {
  filter {
    name   = "tag:Name"
    values = ["example-vpc"]
  }
}

data "aws_subnet_ids" "example" {
  vpc_id = data.aws_vpc.example.id
}

# Example Security Group (replace with actual ID)
data "aws_security_group" "example" {
  filter {
    name   = "tag:Name"
    values = ["example-sg"]
  }
}

# Serverless MSK Cluster
resource "aws_msk_serverless_cluster" "example" {
  cluster_name = "example-serverless-cluster"

  vpc_config {
    subnet_ids         = data.aws_subnet_ids.example.ids
    security_group_ids = [data.aws_security_group.example.id]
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