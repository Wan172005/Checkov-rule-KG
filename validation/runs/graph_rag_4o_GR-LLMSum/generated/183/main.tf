provider "aws" {
  region = "us-east-1"
}

# SageMaker Endpoint Configuration
resource "aws_sagemaker_endpoint_configuration" "endpoint_config" {
  name = "my-sagemaker-endpoint-config"

  production_variants {
    variant_name           = "variant-1"
    model_name             = "my-sagemaker-model" # Replace with your SageMaker model name
    initial_instance_count = 1
    instance_type          = "ml.t2.medium"
  }

  tags = {
    Environment = "dev"
    Project     = "sagemaker-endpoint"
  }
}

# SageMaker Endpoint
resource "aws_sagemaker_endpoint" "endpoint" {
  name                 = "my-sagemaker-endpoint"
  endpoint_config_name = aws_sagemaker_endpoint_configuration.endpoint_config.name

  tags = {
    Environment = "dev"
    Project     = "sagemaker-endpoint"
  }
}