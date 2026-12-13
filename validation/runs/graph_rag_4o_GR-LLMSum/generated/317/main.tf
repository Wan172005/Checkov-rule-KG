provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Video Content
resource "aws_s3_bucket" "video_bucket" {
  bucket = "video-streaming-site-content"
  acl    = "private"

  tags = {
    Name        = "VideoStreamingSiteContent"
    Environment = "Production"
  }
}

# CloudFront Origin Access Identity for S3 Access
resource "aws_cloudfront_origin_access_identity" "origin_access_identity" {
  comment = "Access Identity for CloudFront to access S3 bucket"
}

# Attach Bucket Policy to Allow CloudFront Access
resource "aws_s3_bucket_policy" "video_bucket_policy" {
  bucket = aws_s3_bucket.video_bucket.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect    = "Allow",
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.origin_access_identity.iam_arn
        },
        Action    = "s3:GetObject",
        Resource  = "${aws_s3_bucket.video_bucket.arn}/*"
      }
    ]
  })
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name = aws_s3_bucket.video_bucket.bucket_regional_domain_name
    origin_id   = "S3-video-origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.origin_access_identity.cloudfront_access_identity_path
    }
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront Distribution for Video Streaming Site"
  default_root_object = "index.html"

  default_cache_behavior {
    target_origin_id = "S3-video-origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    compress         = true

    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS Managed Cache Policy (CachingOptimized)
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name        = "VideoStreamingCloudFront"
    Environment = "Production"
  }
}

# Route53 Hosted Zone
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreamingexample.com"
}

# Route53 Record to Point Domain to CloudFront
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site_zone.id
  name    = "www.videostreamingexample.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}