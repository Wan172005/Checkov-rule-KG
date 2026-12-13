# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Attach accelerate configuration to the S3 bucket
resource "aws_s3_bucket_accelerate_configuration" "accelerate_config" {
  bucket = aws_s3_bucket.mybucket.id
  status = "Enabled"
}