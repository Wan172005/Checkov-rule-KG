# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a Lambda Layer Version resource
resource "aws_lambda_layer_version" "lambda_layer" {
  filename            = "lambda_layer_payload.zip" # Local file to upload
  layer_name          = "lambda_layer_name"        # Unique name for the layer
  compatible_runtimes = ["nodejs20.x"]             # Specify compatible runtime
}