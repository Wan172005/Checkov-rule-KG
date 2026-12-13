provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "pdf_bucket" {
  bucket = "my-pdf-storage-bucket" # Replace with a unique bucket name
  acl    = "private"

  tags = {
    Name        = "PDFStorageBucket"
    Environment = "Production"
  }
}

resource "aws_s3_object" "pdf_upload" {
  bucket = aws_s3_bucket.pdf_bucket.id
  key    = "test.pdf" # The name of the file in the bucket
  source = "assets/test.pdf" # Path to the local file
  acl    = "private" # Ensure the file is private

  content_type = "application/pdf" # Specify the MIME type for the PDF
}