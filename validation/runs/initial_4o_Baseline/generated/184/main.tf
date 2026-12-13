provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_exec_role" {
  name = "sagemaker_exec_role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "sagemaker.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_iam_policy" "sagemaker_policy" {
  name   = "sagemaker_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sagemaker:*"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:*"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_exec_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

resource "aws_sagemaker_model" "sagemaker_model" {
  name                   = "my_model"
  execution_role_arn    = aws_iam_role.sagemaker_exec_role.arn
  primary_container {
    image = "123456789012.dkr.ecr.us-west-2.amazonaws.com/my-image:latest"
    model_data_url = "s3://my-bucket/path/to/model.tar.gz"
    environment = {
      "EXAMPLE_ENV_VAR" = "example_value"
    }
  }
}

resource "aws_sagemaker_endpoint_configuration" "endpoint_config" {
  name = "my-endpoint-config"
  
  production_variants {
    variant_name       = "AllTraffic"
    model_name         = aws_sagemaker_model.sagemaker_model.name
    initial_instance_count = 1
    instance_type     = "ml.m5.large"
  }
}

resource "aws_sagemaker_endpoint" "sagemaker_endpoint" {
  name                = "my-endpoint"
  endpoint_config_name = aws_sagemaker_endpoint_configuration.endpoint_config.name
}