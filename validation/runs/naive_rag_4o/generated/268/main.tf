terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "image_bucket" {
  bucket = "my-website-images-bucket"
  acl    = "public-read"

  tags = {
    Name        = "WebsiteImagesBucket"
    Environment = "Production"
  }

  versioning {
    enabled = true
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

resource "aws_s3_bucket_object" "example_image" {
  bucket = aws_s3_bucket.image_bucket.id
  key    = "example-image.jpg"
  source = "path/to/example-image.jpg"
  acl    = "public-read"

  content_type = "image/jpeg"

  tags = {
    Name = "ExampleImage"
  }
}

output "bucket_name" {
  value = aws_s3_bucket.image_bucket.bucket
}

output "example_image_url" {
  value = "https://${aws_s3_bucket.image_bucket.bucket}.s3.amazonaws.com/${aws_s3_bucket_object.example_image.key}"
}