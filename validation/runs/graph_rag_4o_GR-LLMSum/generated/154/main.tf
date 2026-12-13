# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a Lambda Layer Version resource
resource "aws_lambda_layer_version" "lambda_layer" {
  filename           = "lambda_layer_payload.zip" # Path to the deployment package
  layer_name         = "example_lambda_layer"     # Unique name for the Lambda Layer
  compatible_runtimes = ["nodejs20.x"]            # Compatible runtime for the layer

  # Optional: Add a description for clarity
  description = "This is an example Lambda Layer created using Terraform."
}