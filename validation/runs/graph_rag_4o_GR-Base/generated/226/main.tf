provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for the DAX cluster
resource "aws_iam_role" "dax_role" {
  name = "dax-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dax.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to DynamoDB
resource "aws_iam_policy" "dax_policy" {
  name        = "dax-cluster-policy"
  description = "Policy for DAX cluster to access DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "dynamodb:*",
          "cloudwatch:*",
          "logs:*",
          "sns:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "dax_policy_attachment" {
  role       = aws_iam_role.dax_role.name
  policy_arn = aws_iam_policy.dax_policy.arn
}

# Create the DAX cluster
resource "aws_dax_cluster" "example" {
  cluster_name       = "example-dax-cluster"
  iam_role_arn       = aws_iam_role.dax_role.arn
  node_type          = "dax.r4.large"
  replication_factor = 1

  tags = {
    Environment = "Production"
    Project     = "DAXClusterSetup"
  }
}