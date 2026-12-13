provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "image_bucket" {
  bucket = "my-website-images-bucket-12345" # Replace with a globally unique name
  acl    = "public-read"

  tags = {
    Name        = "ImageBucket"
    Environment = "Production"
  }
}

# Upload an image to the S3 bucket
resource "aws_s3_object" "image" {
  bucket = aws_s3_bucket.image_bucket.id
  key    = "example-image.jpg" # The name of the object in the bucket
  source = "path/to/local/example-image.jpg" # Replace with the path to your local image file
  acl    = "public-read"

  content_type = "image/jpeg" # MIME type for the image
}

output "image_url" {
  value = "https://${aws_s3_bucket.image_bucket.bucket}.s3.amazonaws.com/${aws_s3_object.image.key}"
}