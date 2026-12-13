provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_execution_role" {
  name = "SageMakerExecutionRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_sagemaker_domain" "example" {
  domain_name           = "example-domain"
  auth_mode             = "IAM"
  default_user_settings = {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }
}

resource "aws_sagemaker_user_profile" "example" {
  domain_id         = aws_sagemaker_domain.example.id
  user_profile_name = "example-user-profile"
}

resource "aws_sagemaker_space" "example" {
  domain_id  = aws_sagemaker_domain.example.id
  space_name = "example-space"
  space_display_name = "Example SageMaker Space"
  ownership_settings = {
    owner_user_profile_name = aws_sagemaker_user_profile.example.user_profile_name
  }
  space_settings = {
    jupyter_server_app_settings = {
      default_resource_spec = {
        instance_type = "ml.t3.medium"
      }
    }
  }
}

output "sagemaker_space_url" {
  value = aws_sagemaker_space.example.url
}