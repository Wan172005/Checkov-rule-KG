provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
  acl    = "private"
}

resource "aws_s3_bucket_intelligent_tiering_configuration" "mybucket_intelligent_tiering" {
  bucket = aws_s3_bucket.mybucket.id
  id     = "my-intelligent-tiering-config"

  intelligent_tiering_configuration {
    name = "my-intelligent-tiering"

    status = "Enabled"

    tier {
      name                = "Archive"
      days_after_access   = 90
    }
  }
}