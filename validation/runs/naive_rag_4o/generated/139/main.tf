provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "RedshiftClusterRole"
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

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_redshift_cluster" "single_node_cluster" {
  cluster_identifier              = "my-redshift-cluster"
  node_type                       = "dc2.large"
  cluster_type                    = "single-node"
  master_username                 = "adminuser"
  master_password                 = "Admin1234"
  database_name                   = "mydatabase"
  iam_roles                       = [aws_iam_role.redshift_role.arn]
  automated_snapshot_retention_period = 1
  port                            = 5439
  encrypted                       = true
  availability_zone               = "us-east-1a"
  preferred_maintenance_window    = "mon:03:00-mon:04:00"
}