provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket
resource "aws_s3_bucket" "main_bucket" {
  bucket = "mybucket"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

# Analytics destination S3 bucket
resource "aws_s3_bucket" "analytics_bucket" {
  bucket = "analytics-destination-bucket"

  tags = {
    Name        = "Analytics Destination Bucket"
    Environment = "Production"
  }
}

# Analytics configuration for the main bucket
resource "aws_s3_bucket_analytics_configuration" "main_bucket_analytics" {
  bucket = aws_s3_bucket.main_bucket.id
  name   = "EntireBucketAnalytics"

  storage_class_analysis {
    data_export {
      destination {
        s3_bucket_destination {
          bucket_arn = aws_s3_bucket.analytics_bucket.arn
        }
      }
    }
  }
}