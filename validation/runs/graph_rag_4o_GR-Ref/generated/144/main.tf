provider "aws" {
  region = "us-east-1"
}

# IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name = "redshift-iam-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM Role
resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Redshift Cluster
resource "aws_redshift_cluster" "high_availability" {
  cluster_identifier               = "high-availability-cluster"
  node_type                        = "dc2.large"
  cluster_type                     = "multi-node"
  number_of_nodes                  = 2
  master_username                  = "adminuser"
  master_password                  = "SecurePass123!"
  database_name                    = "highavailabilitydb"
  availability_zone                = "us-east-1a"
  availability_zone_relocation_enabled = true
  publicly_accessible              = false
  encrypted                        = true
  iam_roles                        = [aws_iam_role.redshift_role.arn]
  apply_immediately                = true

  tags = {
    Environment = "Production"
    Project     = "HighAvailabilityRedshift"
  }
}