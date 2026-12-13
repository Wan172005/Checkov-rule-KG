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

resource "aws_s3_bucket" "pike_bucket" {
  bucket = "pike-680235478471"

  tags = {
    Name        = "pike-680235478471"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "pike_bucket_acl" {
  bucket = aws_s3_bucket.pike_bucket.id
  acl    = "private"
}

resource "aws_s3_bucket_request_payment_configuration" "pike_request_payment" {
  bucket = aws_s3_bucket.pike_bucket.id
  payer  = "Requester"
}