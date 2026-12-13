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
  filename           = "lambda_layer_payload.zip"
  layer_name         = "example_lambda_layer"
  compatible_runtimes = ["nodejs20.x"]

  description = "An example Lambda Layer created from lambda_layer_payload.zip"
}