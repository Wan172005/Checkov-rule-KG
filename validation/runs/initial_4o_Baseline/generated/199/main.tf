provider "aws" {
  region = "us-west-2"
}

resource "aws_dax_cluster" "my_dax_cluster" {
  cluster_name           = "my-dax-cluster"
  node_type              = "dax.r4.large"
  replication_factor     = 1
  iam_role_arn          = aws_iam_role.dax_role.arn
  parameter_group_name   = aws_dax_parameter_group.dax_param_group.name

  tags = {
    Name = "MyDaxCluster"
  }
}

resource "aws_iam_role" "dax_role" {
  name               = "MyDaxRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "dax.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy_attachment" "dax_role_policy_attachment" {
  name       = "MyDaxRolePolicyAttachment"
  roles      = [aws_iam_role.dax_role.name]
  policies   = [aws_iam_policy.dax_policy.arn]
}

resource "aws_iam_policy" "dax_policy" {
  name        = "MyDaxPolicy"
  description = "Policy for DAX access"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "dynamodb:*"
      ]
      Effect = "Allow"
      Resource = "*"
    }]
  })
}

resource "aws_dax_parameter_group" "dax_param_group" {
  name = "MyDaxParameterGroup"

  parameter {
    name  = "IAMRoleArn"
    value = aws_iam_role.dax_role.arn
  }
}