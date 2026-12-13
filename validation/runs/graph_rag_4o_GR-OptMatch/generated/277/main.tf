provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
  acl    = "private"

  tags = {
    Name        = "mybucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_versioning" "mybucket_versioning" {
  bucket = aws_s3_bucket.mybucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_object" "mybucket_object" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "uploaded_file"
  source = "path/to/file"

  etag = filemd5("path/to/file")
}