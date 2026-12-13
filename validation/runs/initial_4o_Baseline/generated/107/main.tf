provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "sample" {
  bucket = "sample"
  acl    = "private"
  
  versioning {
    enabled = true
  }
  
  expected_bucket_owner = "123456789012"
}

output "bucket_name" {
  value = aws_s3_bucket.sample.bucket
}