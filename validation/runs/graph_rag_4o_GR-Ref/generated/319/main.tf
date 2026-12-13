provider "aws" {
  region = "us-east-1"
}

# S3 Bucket
resource "aws_s3_bucket" "video_content" {
  bucket = "video-content-bucket"

  tags = {
    Name        = "Video Content Bucket"
    Environment = "Production"
  }
}

# CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "s3_access_control" {
  name                              = "s3-video-content-access-control"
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
  price_class     = "PriceClass_200"
  is_ipv6_enabled = true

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
    Name        = "Video Distribution"
    Environment = "Production"
  }
}

# Route53 Hosted Zone
resource "aws_route53_zone" "netflix_zone" {
  name = "netflix.com"
}

# Route53 Records
resource "aws_route53_record" "www_record" {
  zone_id = aws_route53_zone.netflix_zone.id
  name    = "www.netflix.com"
  type    = "A"
  ttl     = 300
  records = [aws_cloudfront_distribution.video_distribution.domain_name]
}

resource "aws_route53_record" "api_record" {
  zone_id = aws_route53_zone.netflix_zone.id
  name    = "api.netflix.com"
  type    = "A"
  ttl     = 300
  records = [aws_cloudfront_distribution.video_distribution.domain_name]
}