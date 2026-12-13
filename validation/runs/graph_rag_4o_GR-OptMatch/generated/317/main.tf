provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store video content
resource "aws_s3_bucket" "video_bucket" {
  bucket = "video-streaming-site-bucket"
  acl    = "private"

  tags = {
    Name = "VideoStreamingSiteBucket"
  }
}

# Create an IAM role for CloudFront to access the S3 bucket
resource "aws_iam_role" "cloudfront_access_role" {
  name = "cloudfront-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_policy" "cloudfront_access_policy" {
  name        = "cloudfront-access-policy"
  description = "Policy for CloudFront to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.video_bucket.arn,
          "${aws_s3_bucket.video_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cloudfront_access_attachment" {
  role       = aws_iam_role.cloudfront_access_role.name
  policy_arn = aws_iam_policy.cloudfront_access_policy.arn
}

# Create a CloudFront distribution
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name = aws_s3_bucket.video_bucket.bucket_regional_domain_name
    origin_id   = "videoS3Origin"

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
    target_origin_id = "videoS3Origin"
    viewer_protocol_policy = "redirect-to-https"

    compress = true

    cache_policy_id = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad" # AWS Managed Caching Policy (CachingDisabled)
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

# Create a CloudFront origin access identity
resource "aws_cloudfront_origin_access_identity" "default" {
  comment = "Access identity for video streaming site"
}

# Create a Route53 hosted zone for the custom domain
resource "aws_route53_zone" "video_site_zone" {
  name = "example.com"
}

# Create a Route53 record to point the domain to the CloudFront distribution
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site_zone.id
  name    = "www.example.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}