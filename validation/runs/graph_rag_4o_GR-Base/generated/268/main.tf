provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "image_bucket" {
  bucket = "my-website-images-bucket"
  acl    = "public-read"

  tags = {
    Name        = "WebsiteImagesBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_policy" "public_read_policy" {
  bucket = aws_s3_bucket.image_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.image_bucket.arn}/*"
      }
    ]
  })
}

resource "aws_s3_object" "image_file" {
  bucket = aws_s3_bucket.image_bucket.id
  key    = "example-image.jpg"
  source = "path/to/example-image.jpg"
  acl    = "public-read"

  tags = {
    Name = "ExampleImage"
  }
}