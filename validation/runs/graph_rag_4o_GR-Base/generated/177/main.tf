provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker Image
resource "aws_iam_role" "sagemaker_image_role" {
  name               = "sagemaker-image-role"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_image_policy.json
}

data "aws_iam_policy_document" "sagemaker_image_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

# SageMaker Image Resource
resource "aws_sagemaker_image" "example" {
  image_name = "example-sagemaker-image"
  role_arn   = aws_iam_role.sagemaker_image_role.arn

  tags = {
    Environment = "Production"
    Project     = "SageMakerImage"
  }
}