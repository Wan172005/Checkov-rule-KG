provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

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

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

resource "aws_security_group" "redshift_sg" {
  name_prefix = "redshift-sg-"

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for demonstration purposes; restrict in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your actual subnet IDs
  description = "Subnet group for Redshift cluster"
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier       = "example-redshift-cluster"
  node_type                = "dc2.large"
  cluster_type             = "multi-node"
  number_of_nodes          = 2
  master_username          = "adminuser"
  master_password          = "Admin1234" # Ensure this meets security requirements
  iam_roles                = [aws_iam_role.redshift_role.arn]
  vpc_security_group_ids   = [aws_security_group.redshift_sg.id]
  cluster_subnet_group_name = aws_redshift_subnet_group.redshift_subnet_group.name
  database_name            = "exampledb"
}

resource "aws_redshift_endpoint_authorization" "redshift_endpoint_auth" {
  account           = "012345678910"
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier
}