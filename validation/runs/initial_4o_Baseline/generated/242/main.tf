provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "neptune_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "neptune_subnet_1" {
  vpc_id            = aws_vpc.neptune_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "neptune_subnet_2" {
  vpc_id            = aws_vpc.neptune_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier = "example-neptune-cluster"
  engine            = "neptune"

  iam_roles = [aws_iam_role.neptune_role.arn]

  skip_final_snapshot = true
}

resource "aws_iam_role" "neptune_role" {
  name = "neptune-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "neptune.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_neptune_cluster_instance" "neptune_instance" {
  count              = 2
  cluster_identifier = aws_neptune_cluster.neptune_cluster.id
  instance_class     = "db.r5.large"
}

output "subnet_ids" {
  value = [
    aws_subnet.neptune_subnet_1.id,
    aws_subnet.neptune_subnet_2.id
  ]
}