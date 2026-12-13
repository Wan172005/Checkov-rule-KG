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

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-ttl-bucket"
  acl    = "private"

  versioning {
    enabled = true
  }

  tags = {
    Name        = "ExampleTTLBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "example_lifecycle" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    id     = "ExpireObjectsAfterTTL"
    status = "Enabled"

    expiration {
      days = 30 # Custom TTL: Objects will expire after 30 days
    }

    filter {
      prefix = "" # Apply to all objects in the bucket
    }
  }
}

output "bucket_name" {
  value = aws_s3_bucket.example_bucket.bucket
}