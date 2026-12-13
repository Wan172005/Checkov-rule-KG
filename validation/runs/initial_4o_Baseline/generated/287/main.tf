provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-terraform-2023"
  acl    = "private"
}

resource "aws_s3_bucket_payment_configuration" "example_payment" {
  bucket = aws_s3_bucket.example_bucket.id

  bypass_governance_retention = false
  payer                       = "BucketOwner"
}

output "bucket_name" {
  value = aws_s3_bucket.example_bucket.bucket
}