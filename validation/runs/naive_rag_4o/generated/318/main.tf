provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store video content
resource "aws_s3_bucket" "video_content" {
  bucket = "video-streaming-site-content"
  acl    = "private"

  tags = {
    Name = "VideoStreamingSiteContent"
  }
}

# Create an S3 bucket policy to allow CloudFront access
resource "aws_s3_bucket_policy" "video_content_policy" {
  bucket = aws_s3_bucket.video_content.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.video_content.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_origin_access_control.oac.arn
          }
        }
      }
    ]
  })
}

# Create a CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "oac" {
  name       = "video-streaming-oac"
  origin_type = "s3"
  signing_behavior = "always"
  signing_protocol = "sigv4"
}

# Create a CloudFront distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"

  origin {
    domain_name              = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id                = "video-content-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
    s3_origin_config {
      origin_access_identity = null
    }
  }

  default_cache_behavior {
    target_origin_id       = "video-content-origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS Managed Cache Policy for optimized caching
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
    Name = "VideoStreamingDistribution"
  }
}

# Create a Route53 hosted zone
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreaming.com"
}

# Create a Route53 record for the CloudFront distribution
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site_zone.id
  name    = "www.videostreaming.com"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}