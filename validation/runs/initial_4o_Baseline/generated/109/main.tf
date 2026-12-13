provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "wellcomecollection_platform_infra" {
  bucket = "wellcomecollection-platform-infra"
  acl    = "private"

  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }

  lifecycle_rule {
    id      = "delete_tmp_objects"
    enabled = true

    filter {
      prefix = "tmp/"
    }

    expiration {
      days = 30
    }
  }

  lifecycle_rule {
    id      = "transition_old_versions"
    enabled = true

    noncurrent_version_expiration {
      days = 90
    }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}