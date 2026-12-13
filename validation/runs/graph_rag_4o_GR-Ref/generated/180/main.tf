provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker Notebook Instance
resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-notebook-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Name = "SageMakerNotebookRole"
  }
}

# SageMaker Code Repository
resource "aws_sagemaker_code_repository" "code_repo" {
  code_repository_name = "terraform-provider-aws-repo"

  git_config {
    repository_url = "https://github.com/hashicorp/terraform-provider-aws.git"
  }

  tags = {
    Name = "TerraformProviderAWSRepo"
  }
}

# SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook" {
  name          = "terraform-sagemaker-notebook"
  instance_type = "ml.t2.medium"
  role_arn      = aws_iam_role.sagemaker_role.arn

  default_code_repository = aws_sagemaker_code_repository.code_repo.code_repository_name

  tags = {
    Name = "TerraformSageMakerNotebook"
  }
}