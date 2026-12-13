provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-cluster-role"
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
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier                  = "my-redshift-cluster"
  node_type                           = "dc2.large"
  number_of_nodes                     = 2
  master_username                     = "admin"
  master_password                     = "StrongPassword123!"
  iam_roles                           = [aws_iam_role.redshift_role.arn]
  automated_snapshot_retention_period = 7
  availability_zone                   = "us-east-1a"
  port                                = 5439
  cluster_type                        = "multi-node"
  preferred_maintenance_window        = "sun:03:00-sun:04:00"
}

resource "aws_redshift_snapshot_copy_grant" "snapshot_copy_grant" {
  snapshot_copy_grant_name = "redshift-snapshot-copy-grant"
}

resource "aws_redshift_cluster" "redshift_cluster_snapshot_copy" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier
  snapshot_copy {
    destination_region = "us-east-2"
    grant_name         = aws_redshift_snapshot_copy_grant.snapshot_copy_grant_name
    retention_period   = 7
  }
}

output "redshift_cluster_endpoint" {
  value = aws_redshift_cluster.redshift_cluster.endpoint
}

output "redshift_cluster_id" {
  value = aws_redshift_cluster.redshift_cluster.cluster_identifier
}