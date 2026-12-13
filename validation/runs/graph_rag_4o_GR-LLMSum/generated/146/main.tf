provider "aws" {
  region = "us-east-1"
}

# Create IAM Role
resource "aws_iam_role" "redshift_role" {
  name               = "RedshiftIAMRole"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "redshift.amazonaws.com"
      }
    }
  ]
}
EOF
}

# Attach Policy to IAM Role
resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Create Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Associate IAM Role with Redshift Cluster
  default_iam_role_arn = aws_iam_role.redshift_role.arn
}

output "redshift_cluster_endpoint" {
  value = aws_redshift_cluster.example.endpoint
}

output "redshift_cluster_iam_role" {
  value = aws_iam_role.redshift_role.arn
}