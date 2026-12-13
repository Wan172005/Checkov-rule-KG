provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "source_bucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket" "analytics_bucket" {
  bucket = "mybucket-analytics-results"
}

resource "aws_s3_bucket_analytics_configuration" "example" {
  bucket               = aws_s3_bucket.source_bucket.id
  name                 = "my_analytics_configuration"
  storage_class_analysis {
    data_export {
      s3_bucket_destination {
        format        = "S3BatchOperations_CSV_20180820"
        bucket       = aws_s3_bucket.analytics_bucket.id
        prefix       = "analytics/"
        bucket_account_id = data.aws_caller_identity.current.account_id
      }
      // Note: You can specify other export options such as specifying a report format if needed.
    }
  }
}

data "aws_caller_identity" "current" {}