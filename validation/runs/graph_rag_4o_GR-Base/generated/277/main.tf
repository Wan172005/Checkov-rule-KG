terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
  acl    = "private" # Default ACL for the bucket
}

resource "aws_s3_object" "myfile" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "uploaded_file" # Name of the object in the bucket
  source = "path/to/file"  # Path to the file to be uploaded

  # Generate an MD5 checksum for the file to ensure integrity
  etag = filemd5("path/to/file")
}