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

resource "aws_s3_bucket_request_payment_configuration" "pike_request_payment" {
  bucket = aws_s3_bucket.pike_bucket.id
  payer  = "Requester"
}