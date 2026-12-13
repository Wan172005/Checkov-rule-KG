provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket" "analytics_destination" {
  bucket = "analytics-destination"
}

resource "aws_s3_bucket_analytics_configuration" "mybucket_analytics" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "EntireBucket"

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