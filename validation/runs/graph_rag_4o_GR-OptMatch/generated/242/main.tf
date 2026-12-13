provider "aws" {
  region = "us-east-1"
}

# Variables
variable "vpc_id" {
  description = "The ID of the VPC where the subnets will be created"
  default     = "vpc-12345678" # Replace with your VPC ID
}

variable "subnet_cidr_blocks" {
  description = "The CIDR blocks for the subnets"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "availability_zones" {
  description = "The availability zones for the subnets"
  default     = ["us-east-1a", "us-east-1b"]
}

# Create Subnets
resource "aws_subnet" "example" {
  count                   = 2
  vpc_id                  = var.vpc_id
  cidr_block              = var.subnet_cidr_blocks[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "example-subnet-${count.index + 1}"
  }
}

# Create Neptune Subnet Group
resource "aws_neptune_subnet_group" "example" {
  name       = "example-neptune-subnet-group"
  subnet_ids = aws_subnet.example[*].id

  tags = {
    Name = "example-neptune-subnet-group"
  }
}

# Create Neptune Cluster
resource "aws_neptune_cluster" "example" {
  cluster_identifier                  = "example-neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name

  tags = {
    Name = "example-neptune-cluster"
  }
}

# Create Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "example" {
  count              = 1
  cluster_identifier = aws_neptune_cluster.example.id
  engine             = "neptune"
  instance_class     = "db.r4.large"
  apply_immediately  = true

  tags = {
    Name = "example-neptune-cluster-instance"
  }
}