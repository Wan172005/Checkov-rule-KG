provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "redshift_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "redshift_subnet_a" {
  vpc_id                  = aws_vpc.redshift_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
}

resource "aws_subnet" "redshift_subnet_b" {
  vpc_id                  = aws_vpc.redshift_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
}

resource "aws_security_group" "redshift_sg" {
  name        = "redshift-security-group"
  vpc_id      = aws_vpc.redshift_vpc.id

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # Allow access only within the VPC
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
  subnet_ids = [aws_subnet.redshift_subnet_a.id, aws_subnet.redshift_subnet_b.id]
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier                  = "high-availability-cluster"
  node_type                           = "dc2.large" # Choose an appropriate node type
  number_of_nodes                     = 2           # Multi-node setup
  database_name                       = "exampledb"
  master_username                     = "admin"
  master_password                     = "SuperSecretPassword123!"
  cluster_type                        = "multi-node"
  cluster_subnet_group_name           = aws_redshift_subnet_group.redshift_subnet_group.name
  vpc_security_group_ids              = [aws_security_group.redshift_sg.id]
  automated_snapshot_retention_period = 7           # Retain snapshots for 7 days
  encrypted                           = true
  publicly_accessible                 = false
  availability_zone_relocation_enabled = true       # Allow relocation across AZs
  allow_version_upgrade               = true
  apply_immediately                   = true
  port                                = 5439
  preferred_maintenance_window        = "sun:03:00-sun:04:00"
}

output "redshift_endpoint" {
  value = aws_redshift_cluster.redshift_cluster.endpoint
}

output "redshift_cluster_id" {
  value = aws_redshift_cluster.redshift_cluster.cluster_identifier
}