provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
  versioning {
    enabled = true
  }

  object_lock_configuration {
    object_lock_enabled = "Enabled"

    rule {
      default_retention {
        mode  = "COMPLIANCE"
        days  = 5
      }
    }
  }
}

output "bucket_arn" {
  value = aws_s3_bucket.myapplication.arn
}

output "bucket_id" {
  value = aws_s3_bucket.myapplication.id
}