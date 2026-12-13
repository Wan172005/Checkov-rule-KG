provider "aws" {
  region = "us-east-1"
}

# Route53 Hosted Zone
resource "aws_route53_zone" "netflix_zone" {
  name = "netflix.com"
}

# CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "s3_oac" {
  name                              = "s3-video-content-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name              = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id                = "s3_video_content_origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_oac.id
  }

  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_200"

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "s3_video_content_origin"
    viewer_protocol_policy = "allow-all"
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["US", "CA", "GB", "DE"]
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Environment = "Production"
  }
}

# Route53 Record for CloudFront Distribution (A Record)
resource "aws_route53_record" "cloudfront_a_record" {
  zone_id = aws_route53_zone.netflix_zone.zone_id
  name    = "www.netflix.com"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

# Route53 Record for CloudFront Distribution (AAAA Record)
resource "aws_route53_record" "cloudfront_aaaa_record" {
  zone_id = aws_route53_zone.netflix_zone.zone_id
  name    = "www.netflix.com"
  type    = "AAAA"
  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

# S3 Bucket for Video Content (Required for CloudFront Origin)
resource "aws_s3_bucket" "video_content" {
  bucket = "netflix-video-content"
  acl    = "private"

  tags = {
    Environment = "Production"
  }
}