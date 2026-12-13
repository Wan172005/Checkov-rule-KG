provider "aws" {
  region = "us-east-1"
}

# Create the primary S3 bucket
resource "aws_s3_bucket" "primary" {
  bucket = "mybucket"
}

# Create the destination S3 bucket for analytics export
resource "aws_s3_bucket" "analytics_destination" {
  bucket = "analytics-destination-bucket"
}

# Add analytics configuration for the primary S3 bucket
resource "aws_s3_bucket_analytics_configuration" "analytics_config" {
  bucket = aws_s3_bucket.primary.id
  name   = "EntireBucketAnalytics"

  storage_class_analysis {
    data_export {
      destination {
        s3_bucket_destination {
          bucket_arn = aws_s3_bucket.analytics_destination.arn
        }
      }
    }
  }
}