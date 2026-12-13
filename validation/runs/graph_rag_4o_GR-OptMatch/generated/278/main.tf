provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "pdf_bucket" {
  bucket = "my-pdf-storage-bucket"
  acl    = "private"

  tags = {
    Name        = "PDF Storage Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_object" "pdf_upload" {
  bucket = aws_s3_bucket.pdf_bucket.id
  key    = "test.pdf"
  source = "assets/test.pdf"
  acl    = "private"

  # Optional: Add metadata or content type for the PDF file
  content_type = "application/pdf"
  metadata = {
    uploaded_by = "Terraform"
    purpose     = "Store PDF"
  }
}