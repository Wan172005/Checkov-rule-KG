provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "pdf_bucket" {
  bucket = "my-pdf-storage-bucket"
  acl    = "private"
}

resource "aws_s3_bucket_object" "pdf_object" {
  bucket = aws_s3_bucket.pdf_bucket.id
  key    = "test.pdf"
  source = "assets/test.pdf"
  acl    = "private"
}

output "bucket_name" {
  value = aws_s3_bucket.pdf_bucket.id
}

output "object_url" {
  value = aws_s3_bucket_object.pdf_object.id
}