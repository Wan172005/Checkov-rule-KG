provider "aws" {
  region = "us-east-1"  # Specify your desired AWS region
}

resource "aws_dax_cluster" "example" {
  name             = "example-dax-cluster"
  engine_version   = "1.0"
  node_count       = 1
  iam_role_arn     = aws_iam_role.dax_role.arn
  endpoint_encryption_enabled = false

  parameter_group_name = aws_dax_parameter_group.custom_parameter_group.name

  tags = {
    Name = "example-dax-cluster"
  }
}

resource "aws_iam_role" "dax_role" {
  name               = "dax-role"
  assume_role_policy = data.aws_iam_policy_document.dax_assume_role_policy.json
}

data "aws_iam_policy_document" "dax_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["dax.amazonaws.com"]
    }
  }
}

resource "aws_dax_parameter_group" "custom_parameter_group" {
  name        = "custom-dax-parameter-group"
  description = "Custom DAX parameter group for tuning settings"

  parameters = {
    "maxTTL"          = "300"
    "itemLimit"       = "10000"
    "writeBufferSize" = "52428800"
  }
}