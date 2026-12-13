provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket_metric" "mybucket_metrics" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "mybucket-metric"

  filter {
    prefix = "
    tags = {
      "Environment" = "Production"
    }
  }

  topic = "arn:aws:sns:us-east-1:123456789012:MySNSTopic"

  metrics {
    name     = "AllRequests"
    storage_class_analysis {
      data_export {
        output_schema = "CSV"
        destination {
          bucket_arn = aws_s3_bucket.mybucket.arn
          format     = "S3BatchOperations_CSV_20180820"
        }
      }
    }
  }
}