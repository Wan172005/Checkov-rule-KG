provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftAllCommandsFullAccess"
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier          = "tf-redshift-cluster"
  database_name               = "mydb"
  master_username             = "adminuser"
  master_password             = "AdminPass123!"
  node_type                   = "dc2.large"
  cluster_type                = "multi-node"
  number_of_nodes             = 2
  iam_roles                   = [aws_iam_role.redshift_role.arn]
  automated_snapshot_retention_period = 1
  port                        = 5439
}

resource "aws_redshift_usage_limit" "concurrency_scaling_limit" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.id
  feature_type       = "concurrency-scaling"
  limit_type         = "time"
  amount             = 60
}