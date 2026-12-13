provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store video content
resource "aws_s3_bucket" "video_bucket" {
  bucket = "video-streaming-site-bucket"

  tags = {
    Name        = "VideoStreamingBucket"
    Environment = "Production"
  }
}

# S3 Bucket ACL for private access
resource "aws_s3_bucket_acl" "video_bucket_acl" {
  bucket = aws_s3_bucket.video_bucket.id
  acl    = "private"
}

# CloudFront Origin Access Control to securely access the S3 bucket
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "video-streaming-oac"
  description                       = "Origin Access Control for CloudFront to access S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name              = aws_s3_bucket.video_bucket.bucket_regional_domain_name
    origin_id                = "videoS3Origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  enabled         = true
  is_ipv6_enabled = true
  comment         = "CloudFront distribution for video streaming site"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "videoS3Origin"

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  price_class = "PriceClass_100"

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Environment = "Production"
  }
}