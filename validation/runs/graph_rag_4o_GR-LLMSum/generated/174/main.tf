provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_domain" "example" {
  domain_name = "example-domain"
  auth_mode   = "IAM"
  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }
}

resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "SageMakerExecutionRole"
  }
}

resource "aws_sagemaker_space" "example" {
  domain_id         = aws_sagemaker_domain.example.id
  space_name        = "example-space"
  space_display_name = "Example SageMaker Space"

  tags = {
    Environment = "Development"
    Project     = "AI Studio"
  }

  space_settings {
    app_type = "JupyterLab"

    jupyter_lab_app_settings {
      lifecycle_config_arns = []
    }
  }

  space_sharing_settings {
    sharing_type = "Private"
  }
}