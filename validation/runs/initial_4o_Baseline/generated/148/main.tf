provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift-cluster-role"

  # Assume Role Policy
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
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRedshiftFullAccess"
}

resource "aws_redshift_cluster" "my_cluster" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  master_username   = "masteruser"
  master_password   = "MasterUserPassword1!"
  number_of_nodes   = 2
  iam_roles         = [aws_iam_role.redshift_role.arn]

  # VPC Security Group
  vpc_security_group_ids = [aws_security_group.redshift_sg.id]
}

resource "aws_security_group" "redshift_sg" {
  name        = "redshift_security_group"
  description = "Security group for Redshift cluster"
  vpc_id     = aws_vpc.my_vpc.id

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
}

output "endpoint" {
  value = aws_redshift_cluster.my_cluster.endpoint
}