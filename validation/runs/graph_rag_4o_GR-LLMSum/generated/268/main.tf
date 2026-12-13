provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "image_bucket" {
  bucket = "website-image-storage-bucket"
  acl    = "public-read" # Allow public read access to the bucket

  tags = {
    Name        = "ImageStorageBucket"
    Environment = "Production"
  }
}

# Enable public access to the bucket
resource "aws_s3_bucket_policy" "public_access_policy" {
  bucket = aws_s3_bucket.image_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.image_bucket.arn}/*"
      }
    ]
  })
}

# Upload an example image to the bucket
resource "aws_s3_object" "example_image" {
  bucket = aws_s3_bucket.image_bucket.id
  key    = "example-image.jpg"
  source = "path/to/your/image/example-image.jpg" # Replace with the actual path to your image file
  acl    = "public-read" # Make the object publicly accessible

  tags = {
    Name        = "ExampleImage"
    Environment = "Production"
  }
}