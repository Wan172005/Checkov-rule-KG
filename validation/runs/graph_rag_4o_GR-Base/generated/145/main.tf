provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us_east_2"
  region = "us-east-2"
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_redshift_cluster" "primary_cluster" {
  provider            = aws.us_east_1
  cluster_identifier  = "primary-redshift-cluster"
  database_name       = "primarydb"
  master_username     = "adminuser"
  master_password     = "SecurePass123!"
  node_type           = "dc2.large"
  cluster_type        = "multi-node"
  number_of_nodes     = 2
  iam_roles           = [aws_iam_role.redshift_role.arn]
  publicly_accessible = false
  skip_final_snapshot = true
}

resource "aws_redshift_cluster" "replica_cluster" {
  provider                   = aws.us_east_2
  cluster_identifier         = "replica-redshift-cluster"
  snapshot_cluster_identifier = aws_redshift_cluster.primary_cluster.cluster_identifier
  snapshot_identifier        = aws_redshift_cluster.primary_cluster.cluster_identifier
  database_name              = "replicadb"
  master_username            = "adminuser"
  master_password            = "SecurePass123!"
  node_type                  = "dc2.large"
  cluster_type               = "multi-node"
  number_of_nodes            = 2
  iam_roles                  = [aws_iam_role.redshift_role.arn]
  publicly_accessible        = false
  skip_final_snapshot        = true
}