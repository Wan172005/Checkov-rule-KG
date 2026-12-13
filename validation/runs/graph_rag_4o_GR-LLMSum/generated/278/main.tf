provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "pdf_storage_bucket" {
  bucket = "unique-pdf-storage-bucket-name"
  acl    = "private"

  tags = {
    Name        = "PDFStorageBucket"
    Environment = "Production"
  }
}

resource "aws_s3_object" "pdf_upload" {
  bucket = aws_s3_bucket.pdf_storage_bucket.id
  key    = "test.pdf"
  source = "assets/test.pdf"

  etag = filemd5("assets/test.pdf")

  tags = {
    Name        = "PDFFile"
    Environment = "Production"
  }
}