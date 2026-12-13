provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "pdf_bucket" {
  bucket = "my-pdf-storage-bucket"
  acl    = "private"
}

resource "aws_s3_object" "pdf_upload" {
  bucket = aws_s3_bucket.pdf_bucket.id
  key    = "test.pdf"
  source = "assets/test.pdf"

  # Generate an MD5 checksum for the file to ensure integrity
  etag = filemd5("assets/test.pdf")
}