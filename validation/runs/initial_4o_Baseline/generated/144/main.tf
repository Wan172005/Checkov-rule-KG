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
        Effect    = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_redshift_cluster" "my_cluster" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  cluster_type      = "multi-node"
  number_of_nodes   = 2
  database_name     = "mydb"
  master_username    = "masteruser"
  master_password    = "MasterUserPassword123"
  iam_roles         = [aws_iam_role.redshift_role.arn]

  availability_zone_replicas = ["us-east-1a", "us-east-1b"]

  tags = {
    Name = "MyRedshiftCluster"
  }
}