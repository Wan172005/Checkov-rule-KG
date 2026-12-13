# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name               = "redshift-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

# Attach Policy to IAM Role
resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

# Redshift Cluster
resource "aws_redshift_cluster" "multi_az_cluster" {
  cluster_identifier               = "high-availability-cluster"
  node_type                        = "ra3.xlplus"
  number_of_nodes                  = 2
  cluster_type                     = "multi-node"
  database_name                    = "mydb"
  master_username                  = "adminuser"
  master_password                  = "SecurePassword123"
  multi_az                         = true
  availability_zone_relocation_enabled = true
  availability_zone                = "us-east-1a" # Initial AZ
  default_iam_role_arn             = aws_iam_role.redshift_role.arn
  encrypted                        = true
  publicly_accessible              = false
  skip_final_snapshot              = true

  tags = {
    Environment = "Production"
    Project     = "HighAvailabilityRedshift"
  }
}