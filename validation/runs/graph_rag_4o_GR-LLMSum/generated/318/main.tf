provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for video content
resource "aws_s3_bucket" "video_content" {
  bucket = "video-streaming-site-content"
  acl    = "private"

  tags = {
    Name = "VideoStreamingSiteContent"
  }
}

# Create a CloudFront Origin Access Identity
resource "aws_cloudfront_origin_access_identity" "default" {
  comment = "Access Identity for CloudFront to access S3 bucket"
}

# Attach a bucket policy to restrict access to CloudFront
resource "aws_s3_bucket_policy" "video_content_policy" {
  bucket = aws_s3_bucket.video_content.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect    = "Allow",
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.default.iam_arn
        },
        Action    = "s3:GetObject",
        Resource  = "${aws_s3_bucket.video_content.arn}/*"
      }
    ]
  })
}

# Create a Route53 hosted zone
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreaming.com"
}

# Create a CloudFront distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id   = "S3-video-content-origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.default.cloudfront_access_identity_path
    }
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for video streaming site"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-video-content-origin"
    viewer_protocol_policy = "redirect-to-https"

    compress = true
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
    Name = "VideoStreamingSiteDistribution"
  }
}

# Output the CloudFront domain name
output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.video_distribution.domain_name
}

# Output the Route53 zone name servers
output "route53_name_servers" {
  value = aws_route53_zone.video_site_zone.name_servers
}