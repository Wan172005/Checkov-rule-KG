provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_cluster" "example" {
  cluster_name = "example-dax-cluster"
  node_type    = "dax.r4.large"
  replication_factor = 1
  
  iam_role_arn = aws_iam_role.dax_role.arn
  
  subnet_group_name = aws_dax_subnet_group.example.name
  
  tags = {
    Name = "ExampleDAXCluster"
  }
}

resource "aws_iam_role" "dax_role" {
  name = "dax-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "dax.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_role_policy_attachment" "dax_policy_attachment" {
  role       = aws_iam_role.dax_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_dax_subnet_group" "example" {
  name       = "example-dax-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"]

  tags = {
    Name = "ExampleDAXSubnetGroup"
  }
}