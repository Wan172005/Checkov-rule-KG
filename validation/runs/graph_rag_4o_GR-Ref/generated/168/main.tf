provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for the DAX cluster
data "aws_iam_policy_document" "dax_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["dax.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dax_role" {
  name               = "dax_cluster_role"
  assume_role_policy = data.aws_iam_policy_document.dax_assume_role_policy.json
}

# Create subnets for the DAX cluster
resource "aws_subnet" "subnet1" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "subnet2" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
}

# Fetch the default VPC
data "aws_vpc" "default" {
  default = true
}

# Create a DAX subnet group
resource "aws_dax_subnet_group" "dax_subnet_group" {
  name       = "dax-subnet-group"
  subnet_ids = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]
}

# Create a DAX parameter group (optional)
resource "aws_dax_parameter_group" "dax_parameter_group" {
  name = "dax-parameter-group"

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "100000"
  }
}

# Create the DAX cluster
resource "aws_dax_cluster" "dax_cluster" {
  cluster_name       = "example-dax-cluster"
  iam_role_arn       = aws_iam_role.dax_role.arn
  node_type          = "dax.r4.large"
  replication_factor = 1

  subnet_group_name     = aws_dax_subnet_group.dax_subnet_group.name
  parameter_group_name  = aws_dax_parameter_group.dax_parameter_group.name

  tags = {
    Environment = "Production"
  }
}