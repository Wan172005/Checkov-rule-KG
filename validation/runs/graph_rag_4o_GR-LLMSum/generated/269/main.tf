# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket" # Name of the S3 bucket
}

# Attach an accelerate configuration to the S3 bucket
resource "aws_s3_bucket_accelerate_configuration" "example" {
  bucket = aws_s3_bucket.mybucket.id # Reference the S3 bucket
  status = "Enabled"                 # Enable transfer acceleration
}