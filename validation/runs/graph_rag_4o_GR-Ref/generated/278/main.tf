provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "pdf_storage_bucket" {
  bucket = "my-pdf-storage-bucket" # Replace with a unique bucket name

  tags = {
    Name        = "PDF Storage Bucket"
    Environment = "Production"
  }
}

# Upload the PDF file to the S3 bucket
resource "aws_s3_object" "pdf_upload" {
  bucket = aws_s3_bucket.pdf_storage_bucket.id
  key    = "test.pdf" # Name of the object in the bucket
  source = "assets/test.pdf" # Path to the local file

  content_type = "application/pdf" # Specify the MIME type for the PDF file
}