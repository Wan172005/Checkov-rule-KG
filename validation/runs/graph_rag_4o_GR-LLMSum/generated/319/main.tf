provider "aws" {
  region = "us-east-1"
}

# S3 Bucket (for demonstration purposes)
resource "aws_s3_bucket" "video_content" {
  bucket = "video-content-bucket"
}

# CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "s3_access_control" {
  name                              = "s3-origin-access-control"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name              = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id                = "s3_video_content_origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_access_control.id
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

# Route53 Hosted Zone
resource "aws_route53_zone" "netflix_zone" {
  name = "netflix.com"
}

# Route53 A Record
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.netflix_zone.zone_id
  name    = "www"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

# Route53 CNAME Record
resource "aws_route53_record" "cdn" {
  zone_id = aws_route53_zone.netflix_zone.zone_id
  name    = "cdn"
  type    = "CNAME"
  ttl     = 300
  records = [aws_cloudfront_distribution.video_distribution.domain_name]
}