provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket_object" "myfile" {
  bucket = aws_s3_bucket.mybucket.bucket
  key    = "file"
  source = "path/to/file"
}