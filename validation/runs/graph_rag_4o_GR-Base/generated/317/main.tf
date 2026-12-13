provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for storing video content
resource "aws_s3_bucket" "video_content" {
  bucket = "video-streaming-site-content"

  tags = {
    Name = "Video Streaming Content Bucket"
  }
}

resource "aws_s3_bucket_acl" "video_content_acl" {
  bucket = aws_s3_bucket.video_content.id
  acl    = "private"
}

# IAM Role for CloudFront to access S3
data "aws_iam_policy_document" "cloudfront_s3_access" {
  statement {
    effect = "Allow"

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.video_content.arn}/*"
    ]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cloudfront_s3_role" {
  name               = "cloudfront_s3_access_role"
  assume_role_policy = data.aws_iam_policy_document.cloudfront_s3_access.json
}

resource "aws_cloudfront_origin_access_control" "default" {
  name       = "cloudfront-origin-access-control"
  origin_type = "s3"
  signing_behavior = "always"
  signing_protocol = "sigv4"
}

# CloudFront Distribution for global content delivery
locals {
  s3_origin_id = "videoContentS3Origin"
}

resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name              = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.default.id
    origin_id                = local.s3_origin_id
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Video Streaming Site Distribution"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.s3_origin_id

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

  tags = {
    Environment = "production"
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# Route53 Hosted Zone and DNS Record
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreaming.com"
}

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