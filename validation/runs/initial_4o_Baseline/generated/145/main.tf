provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_redshift_cluster" "main" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  master_username   = "masteruser"
  master_password   = "Masteruser123"
  cluster_type      = "multi-node"
  number_of_nodes   = 2
  iam_roles         = [aws_iam_role.redshift_role.arn]

  tags = {
    Name = "MyRedshiftCluster"
  }
}

provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

resource "aws_redshift_cluster_snapshot" "replica_snapshot" {
  cluster_identifier = aws_redshift_cluster.main.id
  snapshot_identifier = "replica-snapshot"
  depends_on = [aws_redshift_cluster.main]
}

resource "aws_redshift_cluster" "replica" {
  provider           = aws.us-east-2
  cluster_identifier = "my-redshift-replica"
  node_type         = "dc2.large"
  master_username   = aws_redshift_cluster.main.master_username
  master_password   = aws_redshift_cluster.main.master_password
  cluster_type      = "single-node"
  iam_roles         = [aws_iam_role.redshift_role.arn]

  tags = {
    Name = "MyRedshiftReplica"
  }
}