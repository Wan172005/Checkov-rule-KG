provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket"
  
  object_lock_configuration {
    object_lock_enabled = "Compliance"
    
    rule {
      default_retention {
        mode              = "COMPLIANCE"
        days              = 30
      }
    }
  }
}

resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = aws_s3_bucket.example_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = "s3:*"
        Resource = [
          "${aws_s3_bucket.example_bucket.arn}/*",
          aws_s3_bucket.example_bucket.arn
        ]
      }
    ]
  })
}