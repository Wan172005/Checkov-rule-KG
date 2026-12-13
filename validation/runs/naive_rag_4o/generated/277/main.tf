provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"

  tags = {
    Name        = "mybucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_object" "file_upload" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "uploaded_file"
  source = "path/to/file"

  # The filemd5() function ensures the file integrity
  etag = filemd5("path/to/file")
}