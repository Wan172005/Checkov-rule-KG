provider "aws" {
  region = "us-east-1"
}

resource "aws_lambda_layer_version" "lambda_layer" {
  filename            = "lambda_layer_payload.zip"
  layer_name          = "example_lambda_layer"
  compatible_runtimes = ["nodejs20.x"]
  description         = "This is an example Lambda Layer for Node.js runtime."
  license_info        = "MIT"
  skip_destroy        = true
}