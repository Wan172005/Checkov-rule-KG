provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_code_repository" "example" {
  repository_url = "https://github.com/hashicorp/terraform-provider-aws.git"
  code_repository_name = "example-code-repo"
}