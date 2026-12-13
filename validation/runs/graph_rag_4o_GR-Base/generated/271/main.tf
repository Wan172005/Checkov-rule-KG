provider "aws" {
  region = "us-east-1"
}

# Create the primary S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Create the destination S3 bucket for analytics data export
resource "aws_s3_bucket" "analytics_destination" {
  bucket = "analytics-destination"
}

# Add analytics configuration to the primary S3 bucket
resource "aws_s3_bucket_analytics_configuration" "mybucket_analytics" {
  bucket = aws_s3_bucket.mybucket.id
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