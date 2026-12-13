provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_image" "example" {
  image_name = "example-sagemaker-image"
  role_arn   = aws_iam_role.sagemaker_execution_role.arn
}

resource "aws_iam_role" "sagemaker_execution_role" {
  name               = "sagemaker-execution-role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume_role_policy.json
}

data "aws_iam_policy_document" "sagemaker_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    
    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

output "sagemaker_image_arn" {
  value = aws_sagemaker_image.example.arn
}