provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"

  object_lock_configuration {
    object_lock_enabled = true

    rule {
      default_retention {
        days    = 30
        mode    = "GOVERNANCE"
      }
    }
  }
}

resource "aws_s3_bucket_object_lock_configuration" "mybucket_lock" {
  bucket = aws_s3_bucket.mybucket.id

  object_lock_configuration {
    object_lock_enabled = "ENABLED"

    rule {
      default_retention {
        days    = 30
        mode    = "GOVERNANCE"
      }
    }
  }
}