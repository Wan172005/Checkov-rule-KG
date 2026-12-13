provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-lightsail-bucket"
  acl    = "private"
}

resource "aws_iam_role" "lightsail_role" {
  name = "lightsail_distribution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "lightsail.amazonaws.com"
      }
    }]
  })
}

resource "aws_lightsail_distribution" "my_distribution" {
  name              = "my-lightsail-distribution"
  origin             = aws_s3_bucket.my_bucket.id
  is_enabled         = true
  default_cache_behavior {
    target_origin_id = aws_s3_bucket.my_bucket.id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]
  }

  tags = {
    Name = "My Lightsail Distribution"
  }
}