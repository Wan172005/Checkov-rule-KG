provider "aws" {
  region = "us-west-2"
}

resource "aws_lambda_layer_version" "example" {
  layer_name = "example_layer"
  compatible_runtimes = ["nodejs14.x", "python3.8"]
  filename = "lambda_layer_payload.zip"
  
  source_code_hash = filebase64sha256("lambda_layer_payload.zip")
}