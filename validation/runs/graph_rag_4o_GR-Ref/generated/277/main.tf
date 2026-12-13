provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_object" "myfile" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "uploaded-file"
  source = "path/to/file"

  # Ensure file integrity with MD5 hash
  etag = filemd5("path/to/file")
}