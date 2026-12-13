provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_code_repository" "example" {
  code_repository_name = "terraform-provider-aws-repo"

  git_config {
    repository_url = "https://github.com/hashicorp/terraform-provider-aws.git"
  }

  tags = {
    Environment = "Development"
    Project     = "SageMaker"
  }
}