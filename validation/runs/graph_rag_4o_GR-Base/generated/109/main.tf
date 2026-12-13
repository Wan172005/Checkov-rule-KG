provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "wellcomecollection_platform_infra" {
  bucket = "wellcomecollection-platform-infra"
  acl    = "private"

  # Preventive destruction measures
  force_destroy = false

  tags = {
    Name        = "wellcomecollection-platform-infra"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_versioning" "wellcomecollection_platform_infra" {
  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "wellcomecollection_platform_infra" {
  bucket = aws_s3_bucket.wellcomecollection_platform_infra.id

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

  rule {
    id     = "transition-old-versions"
    status = "Enabled"

    noncurrent_version_transition {
      storage_class = "STANDARD_IA"
      days          = 30
    }

    noncurrent_version_expiration {
      days = 90
    }
  }
}