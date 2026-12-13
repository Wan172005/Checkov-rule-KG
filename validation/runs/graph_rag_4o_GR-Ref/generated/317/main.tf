provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store video content
resource "aws_s3_bucket" "video_bucket" {
  bucket = "video-streaming-site-content"

  acl = "private"

  tags = {
    Name        = "VideoStreamingBucket"
    Environment = "Production"
  }
}

# Create a CloudFront Origin Access Identity (OAI)
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for video streaming site"
}

# Attach a bucket policy to allow CloudFront access via OAI
resource "aws_s3_bucket_policy" "video_bucket_policy" {
  bucket = aws_s3_bucket.video_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.oai.iam_arn
        }
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.video_bucket.arn}/*"
      }
    ]
  })
}

# Create a CloudFront distribution for global content delivery
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name = aws_s3_bucket.video_bucket.bucket_regional_domain_name
    origin_id   = "videoS3Origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for video streaming site"
  default_root_object = "index.html"

  default_cache_behavior {
    target_origin_id = "videoS3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]

    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS Managed Cache Policy (CachingOptimized)

    compress = true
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

# Create a Route53 hosted zone for the custom domain
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreamingexample.com"
}

# Create a Route53 record to point the domain to the CloudFront distribution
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