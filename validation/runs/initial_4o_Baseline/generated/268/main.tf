provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "website_images" {
  bucket = "my-website-images-bucket"
  acl    = "public-read"

  tags = {
    Name        = "Website Images Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_policy" "allow_public_read" {
  bucket = aws_s3_bucket.website_images.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website_images.arn}/*"
      }
    ]
  })
}