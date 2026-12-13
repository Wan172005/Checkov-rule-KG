provider "aws" {
  region = "us-west-2"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier          = "example-cluster"
  node_type                   = "dc2.large"
  cluster_type                = "multi-node"
  number_of_nodes             = 2
  master_username             = "masteruser"
  master_password             = "MasterPassword123"
  db_name                     = "exampledb"
  automated_snapshot_retention_period = 1
  
  // Set concurrency scaling limits
  concurrency_scaling_enabled = true
  max_concurrency_scaling_minutes = 60  

  tags = {
    Name = "example-redshift-cluster"
  }
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Effect = "Allow"
        Sid = "
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attach" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRedshiftFullAccess"
  role       = aws_iam_role.redshift_role.name
}