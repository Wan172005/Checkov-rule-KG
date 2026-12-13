provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "dax_role" {
  name = "DAXClusterRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "dax.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_policy" "dax_policy" {
  name        = "DAXClusterPolicy"
  description = "Policy for DAX Cluster Role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "dax:CreateCluster",
          "dax:UpdateCluster",
          "dax:DescribeClusters",
          "dax:DeleteCluster",
          "dax:CreateTable",
          "dax:UpdateTable",
          "dax:DescribeTable",
          "dax:DeleteTable",
          "dax:PutItem",
          "dax:GetItem",
          "dax:Scan",
          "dax:Query"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dax_policy_attachment" {
  policy_arn = aws_iam_policy.dax_policy.arn
  role       = aws_iam_role.dax_role.name
}

resource "aws_dax_cluster" "example" {
  cluster_name = "example-cluster"
  node_type    = "dax.r4.large"
  replication_factor = 1

  iam_role_arn = aws_iam_role.dax_role.arn

  subnet_group = aws_dax_subnet_group.example.name

  endpoint_encryption_enabled = false
}

resource "aws_dax_subnet_group" "example" {
  description = "DAX subnet group"
  subnet_ids  = var.subnet_ids

  tags = {
    Name = "example-dax-subnet-group"
  }
}

variable "subnet_ids" {
  description = "A list of subnet IDs for the DAX cluster"
  type        = list(string)
  default     = ["subnet-0abcd1234", "subnet-0efgh5678"]
}