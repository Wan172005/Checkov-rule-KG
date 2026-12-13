terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "your_bucket_name"

  tags = {
    Name        = "ExampleBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_object" "example_object" {
  bucket = aws_s3_bucket.example_bucket.bucket
  key    = "new_object_key"
  source = "path/to/file"

  metadata = {
    "x-amz-meta-custom-label" = "example-metadata"
  }

  tags = {
    Name        = "ExampleObject"
    Environment = "Production"
  }
}