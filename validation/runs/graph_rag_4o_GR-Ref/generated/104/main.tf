provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my_bucket"

  tags = {
    Name        = "My Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_policy" "deny_specific_ip" {
  bucket = aws_s3_bucket.my_bucket.id

  policy = jsonencode({
    Version   = "2012-10-17"
    Id        = "DenyAccessFromSpecificIP"
    Statement = [
      {
        Sid       = "DenyAllActionsFromSpecificIP"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [
          aws_s3_bucket.my_bucket.arn,
          "${aws_s3_bucket.my_bucket.arn}/*"
        ]
        Condition = {
          IpAddress = {
            "aws:SourceIp" = "203.0.113.0/24"
          }
        }
      }
    ]
  })
}