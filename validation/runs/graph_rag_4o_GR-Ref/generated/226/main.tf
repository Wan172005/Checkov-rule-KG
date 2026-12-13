provider "aws" {
  region = "us-east-1"
}

# IAM Role for DAX Cluster
resource "aws_iam_role" "dax_role" {
  name = "dax-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dax.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Environment = "Production"
  }
}

# DAX Parameter Group
resource "aws_dax_parameter_group" "example" {
  name = "example-parameter-group"

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "100000"
  }

  description = "Custom parameter group for DAX cluster"
}

# DAX Cluster
resource "aws_dax_cluster" "example" {
  cluster_name       = "example-dax-cluster"
  iam_role_arn       = aws_iam_role.dax_role.arn
  node_type          = "dax.r4.large"
  replication_factor = 2

  parameter_group_name = aws_dax_parameter_group.example.name
  description          = "Example DAX cluster"
  tags = {
    Name        = "ExampleDAXCluster"
    Environment = "Production"
  }
}