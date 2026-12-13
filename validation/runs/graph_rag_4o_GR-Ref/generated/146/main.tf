provider "aws" {
  region = "us-east-1"
}

# IAM Role for Redshift
data "aws_iam_policy_document" "redshift_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["redshift.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.redshift_assume_role_policy.json

  tags = {
    Name = "RedshiftClusterRole"
  }
}

# Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  iam_roles = [aws_iam_role.redshift_role.arn]

  tags = {
    Name = "RedshiftCluster"
  }
}