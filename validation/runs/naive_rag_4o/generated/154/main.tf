terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_lambda_layer_version" "lambda_layer" {
  filename            = "lambda_layer_payload.zip"
  layer_name          = "my_lambda_layer"
  compatible_runtimes = ["nodejs20.x"]
  description         = "A Lambda Layer for shared Node.js code."
  source_code_hash    = filebase64sha256("lambda_layer_payload.zip")
}