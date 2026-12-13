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

resource "aws_s3_object" "file_upload" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "file" # The name of the object in the bucket
  source = "path/to/file"

  etag = filemd5("path/to/file")

  tags = {
    UploadedBy = "Terraform"
  }
}