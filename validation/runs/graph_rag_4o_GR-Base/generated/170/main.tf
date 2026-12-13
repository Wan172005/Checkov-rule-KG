provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

# Create subnets within the VPC
resource "aws_subnet" "example1" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
}

resource "aws_subnet" "example2" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
}

# Create an IAM role for DAX
resource "aws_iam_role" "dax_role" {
  name = "dax-role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "dax.amazonaws.com"
      }
    }
  ]
}
EOF
}

# Attach a policy to the IAM role
resource "aws_iam_policy" "dax_policy" {
  name        = "dax-policy"
  description = "Policy for DAX to access DynamoDB"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "dynamodb:*"
      ],
      "Effect": "Allow",
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "dax_policy_attachment" {
  role       = aws_iam_role.dax_role.name
  policy_arn = aws_iam_policy.dax_policy.arn
}

# Create a DAX subnet group
resource "aws_dax_subnet_group" "example" {
  name       = "custom-dax-subnet-group"
  subnet_ids = [aws_subnet.example1.id, aws_subnet.example2.id]
  description = "Custom DAX subnet group"
}

# Create a DAX cluster
resource "aws_dax_cluster" "example" {
  cluster_name       = "custom-dax-cluster"
  iam_role_arn       = aws_iam_role.dax_role.arn
  node_type          = "dax.r4.large"
  replication_factor = 2
  subnet_group_name  = aws_dax_subnet_group.example.name
}