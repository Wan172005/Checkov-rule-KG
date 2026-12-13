# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket with an example name
resource "aws_s3_bucket" "example" {
  bucket = "example-s3-bucket-12345" # Replace with a unique bucket name

  tags = {
    Name        = "Example S3 Bucket"
    Environment = "Dev"
  }
}