provider "aws" {
  region = "us-west-2"
}

resource "aws_sagemaker_domain" "example" {
  domain_name            = "example-sagemaker-domain"
  removal_policy         = "Finalized"
  auth_mode             = "IAM"
  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
    jupyter_server_app_settings {
      lifecycle_config_arn = aws_sagemaker_notebook_instance_lifecycle_configuration.example.arn
    }
  }
}

resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_sagemaker_notebook_instance_lifecycle_configuration" "example" {
  name = "example-notebook-lifecycle-config"

  on_create {
    content = <<EOF
    #! /bin/bash
    echo "Creating notebook instance"
    EOF
  }

  on_start {
    content = <<EOF
    #! /bin/bash
    echo "Starting notebook instance"
    EOF
  }
}