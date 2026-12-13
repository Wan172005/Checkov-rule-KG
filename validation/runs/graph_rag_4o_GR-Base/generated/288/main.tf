provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example" {
  bucket = "my-tf-example-bucket"

  tags = {
    Name        = "My Example Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_request_payment_configuration" "example_payment" {
  bucket = aws_s3_bucket.example.id
  payer  = "BucketOwner"
}