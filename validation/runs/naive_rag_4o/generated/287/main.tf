terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "example" {
  bucket = "example-requester-pays-bucket" # Replace with a unique bucket name
  acl    = "private"                      # Set the bucket ACL to private

  tags = {
    Name        = "ExampleRequesterPaysBucket"
    Environment = "Development"
  }
}

resource "aws_s3_bucket_request_payment_configuration" "example" {
  bucket = aws_s3_bucket.example.id
  payer  = "Requester" # Specifies that the requester pays for download and request fees
}

output "bucket_name" {
  value = aws_s3_bucket.example.bucket
}

output "request_payment_configuration_payer" {
  value = aws_s3_bucket_request_payment_configuration.example.payer
}