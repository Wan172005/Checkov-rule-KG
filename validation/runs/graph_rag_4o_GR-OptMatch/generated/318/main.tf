provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store video content
resource "aws_s3_bucket" "video_bucket" {
  bucket = "video-streaming-site-bucket"
  acl    = "private"

  tags = {
    Name        = "VideoStreamingBucket"
    Environment = "Production"
  }
}

# CloudFront Origin Access Control (OAC)
resource "aws_cloudfront_origin_access_control" "oac" {
  name       = "video-streaming-oac"
  description = "OAC for CloudFront to access S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# S3 Bucket Policy to allow access only via CloudFront OAC
resource "aws_s3_bucket_policy" "video_bucket_policy" {
  bucket = aws_s3_bucket.video_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.video_bucket.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.video_distribution.arn
          }
        }
      }
    ]
  })
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for video streaming site"
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket.video_bucket.bucket_regional_domain_name
    origin_id   = "videoS3Origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_control.oac.id
    }
  }

  default_cache_behavior {
    target_origin_id       = "videoS3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]

    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS Managed Cache Policy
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

# Route53 Hosted Zone
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreaming.com"

  tags = {
    Name = "VideoStreamingZone"
  }
}

# Route53 Record for CloudFront Distribution
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site_zone.zone_id
  name    = "www.videostreaming.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}