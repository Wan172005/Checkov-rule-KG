provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "wellcomecollection_platform_infra" {
  bucket = "wellcomecollection-platform-infra"
  acl    = "private"

  tags = {
    Name        = "wellcomecollection-platform-infra"
    Environment = "Production"
  }
}

# Enable versioning for the bucket
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Configure lifecycle rules for the bucket
resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

  # Rule to delete objects with the "tmp/" prefix after 30 days
  rule {
    id     = "delete-tmp-objects"
    status = "Enabled"

    filter {
      prefix = "tmp/"
    }

    expiration {
      days = 30
    }
  }

  # Rule to manage versioned objects
  rule {
    id     = "manage-versioned-objects"
    status = "Enabled"

    filter {
      prefix = "" # Apply to all objects
    }

    # Transition noncurrent versions to STANDARD_IA after 30 days
    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    # Delete noncurrent versions after 90 days
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}