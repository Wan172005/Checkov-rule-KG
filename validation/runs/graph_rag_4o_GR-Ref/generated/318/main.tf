provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Video Content
resource "aws_s3_bucket" "video_content" {
  bucket = "video-streaming-site-content"

  # Private bucket
  acl = "private"

  tags = {
    Name        = "VideoContentBucket"
    Environment = "Production"
  }
}

# CloudFront Origin Access Control (OAC)
resource "aws_cloudfront_origin_access_control" "oac" {
  name = "video-streaming-oac"

  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for video streaming site"
  default_root_object = "index.html"

  # Origin configuration
  origin {
    domain_name = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id   = "videoContentOrigin"

    s3_origin_config {
      origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
    }
  }

  # Default cache behavior
  default_cache_behavior {
    target_origin_id       = "videoContentOrigin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6" # Managed-CachingOptimized policy
    compress               = true
  }

  # Geo restrictions
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Viewer certificate
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name        = "VideoStreamingDistribution"
    Environment = "Production"
  }
}

# Route53 Hosted Zone
resource "aws_route53_zone" "video_site" {
  name = "videostreaming.example.com"

  tags = {
    Name        = "VideoStreamingHostedZone"
    Environment = "Production"
  }
}

# Route53 Record for CloudFront Distribution
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site.zone_id
  name    = "videostreaming.example.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}