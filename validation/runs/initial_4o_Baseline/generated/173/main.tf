provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name               = "SageMakerExecutionRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonSageMaker-ExecutionPolicy"
}

resource "aws_sagemaker_user_profile" "example" {
  domain_id       = "your-domain-id"  # Replace with valid domain ID
  user_profile_name = "example-user-profile"
  user_settings {
    execution_role = aws_iam_role.sagemaker_role.arn
    jupyter_server_app_settings {
      default_resource_spec {
        instance_type = "ml.t2.medium"
        sage_maker_image_name = "your-image"  # Replace with valid image name
      }
    }
  }
}