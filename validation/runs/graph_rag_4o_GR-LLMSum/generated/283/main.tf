# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-website-bucket" # Replace with a unique bucket name

  tags = {
    Name        = "MyWebsiteBucket"
    Environment = "Production"
  }
}

# Add CORS configuration to the S3 bucket
resource "aws_s3_bucket_cors_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  cors_rule {
    allowed_methods = ["POST", "GET"] # Allow POST and GET methods
    allowed_origins = ["https://domain.com"] # Allow requests from the specified domain
    allowed_headers = ["*"] # Allow all headers
    expose_headers  = ["ETag"] # Expose the ETag header
    max_age_seconds = 3600 # Cache the preflight response for 1 hour
  }
}