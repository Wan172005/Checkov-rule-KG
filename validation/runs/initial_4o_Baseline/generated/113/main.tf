provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "this" {
  bucket = "pike-680235478471"

  request_payment_configuration {
    payer = "Requester"
  }
}