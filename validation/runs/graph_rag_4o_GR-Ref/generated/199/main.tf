provider "aws" {
  region = "us-east-1"
}

# IAM Role for DAX Cluster
data "aws_iam_policy_document" "dax_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["dax.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dax_role" {
  name               = "dax_cluster_role"
  assume_role_policy = data.aws_iam_policy_document.dax_assume_role_policy.json
}

resource "aws_iam_role_policy" "dax_policy" {
  name   = "dax_policy"
  role   = aws_iam_role.dax_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["dynamodb:*"]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Subnet Group for DAX Cluster
resource "aws_dax_subnet_group" "dax_subnet_group" {
  name       = "dax-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"] # Replace with your subnet IDs
}

# Parameter Group for DAX Cluster
resource "aws_dax_parameter_group" "dax_parameter_group" {
  name = "dax-parameter-group"

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "100000"
  }
}

# DAX Cluster
resource "aws_dax_cluster" "dax_cluster" {
  cluster_name       = "example-dax-cluster"
  iam_role_arn       = aws_iam_role.dax_role.arn
  node_type          = "dax.r4.large"
  replication_factor = 1

  parameter_group_name = aws_dax_parameter_group.dax_parameter_group.name
  subnet_group_name    = aws_dax_subnet_group.dax_subnet_group.name

  tags = {
    Environment = "Production"
    Project     = "DAXClusterSetup"
  }
}