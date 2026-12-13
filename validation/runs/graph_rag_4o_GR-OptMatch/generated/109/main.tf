provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "wellcomecollection_platform_infra" {
  bucket = "wellcomecollection-platform-infra"
  acl    = "private"

  force_destroy = false # Prevent accidental deletion of objects
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle_config" {
  depends_on = [aws_s3_bucket_versioning.versioning] # Ensure versioning is enabled first

  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

  rule {
    id     = "tmp-object-deletion"
    status = "Enabled"

    filter {
      prefix = "tmp/"
    }

    expiration {
      days = 30
    }
  }

  rule {
    id     = "version-transition-and-deletion"
    status = "Enabled"

    filter {
      prefix = "" # Apply to all objects
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}