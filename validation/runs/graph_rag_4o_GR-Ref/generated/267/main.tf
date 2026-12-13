provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "s3_lifecycle_role" {
  name = "s3-lifecycle-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Name = "S3 Lifecycle Role"
  }
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket"

  tags = {
    Name        = "Example Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "example_lifecycle" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}