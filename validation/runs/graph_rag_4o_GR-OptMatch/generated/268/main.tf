provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "image_bucket" {
  bucket = "website-image-storage-bucket"
  acl    = "public-read"

  tags = {
    Name        = "WebsiteImageBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "image_bucket_acl" {
  bucket = aws_s3_bucket.image_bucket.id
  acl    = "public-read"
}

resource "aws_s3_object" "image_object" {
  bucket                 = aws_s3_bucket.image_bucket.id
  key                    = "example-image.jpg"
  source                 = "path/to/example-image.jpg" # Replace with the actual path to your image file
  acl                    = "public-read"
  server_side_encryption = "AES256"

  metadata = {
    description = "Image for website display"
    category    = "website-images"
  }
}