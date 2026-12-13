provider "aws" {
  region = "us-east-1"
}

# IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name = "redshift-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach AmazonRedshiftAllCommandsFullAccess policy to the IAM Role
resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftAllCommandsFullAccess"
}

# Redshift Cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier          = "example-redshift-cluster"
  node_type                   = "dc2.large"
  number_of_nodes             = 2
  master_username             = "adminuser"
  master_password             = "AdminPassword123!"
  iam_roles                   = [aws_iam_role.redshift_role.arn]
  automated_snapshot_retention_period = 1
  port                        = 5439
  publicly_accessible         = false
  skip_final_snapshot         = true
}

# Resource Policy for Redshift Cluster
resource "aws_redshift_cluster_iam_roles" "redshift_cluster_iam_roles" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier
  iam_role_arns      = [aws_iam_role.redshift_role.arn]
}

# Example Resource Policy (JSON)
resource "aws_redshift_cluster" "redshift_cluster_policy" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier

  tags = {
    Environment = "Production"
  }
}