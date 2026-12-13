provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-123456"
  acl    = "private"

  versioning {
    enabled = true
  }

  tags = {
    Name        = "ExampleBucket"
    Environment = "Dev"
  }
}