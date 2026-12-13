provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store video content
resource "aws_s3_bucket" "video_content" {
  bucket = "video-streaming-site-content"

  tags = {
    Name        = "Video Streaming Content Bucket"
    Environment = "production"
  }
}

# Set the S3 bucket ACL to private
resource "aws_s3_bucket_acl" "video_content_acl" {
  bucket = aws_s3_bucket.video_content.id
  acl    = "private"
}

# Create an Origin Access Control for CloudFront to securely access the S3 bucket
resource "aws_cloudfront_origin_access_control" "default" {
  name                              = "video-streaming-origin-access-control"
  origin_access_control_type        = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Create a CloudFront distribution for global video content delivery
resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name              = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.default.id
    origin_id                = "videoContentS3Origin"
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for video streaming site"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "videoContentS3Origin"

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
      restriction_type = "whitelist"
      locations        = ["US", "CA", "GB", "DE"]
    }
  }

  tags = {
    Environment = "production"
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# Create a Route53 hosted zone for the video streaming site
resource "aws_route53_zone" "video_site_zone" {
  name = "videostreaming.example.com"

  tags = {
    Environment = "production"
  }
}

# Create a Route53 record to point to the CloudFront distribution
resource "aws_route53_record" "video_site_record" {
  zone_id = aws_route53_zone.video_site_zone.id
  name    = "www.videostreaming.example.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.video_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.video_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

# IAM Role and Policy for CloudFront to access the S3 bucket
resource "aws_iam_role" "cloudfront_s3_access_role" {
  name               = "cloudfront-s3-access-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudfront.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_policy" "cloudfront_s3_access_policy" {
  name        = "cloudfront-s3-access-policy"
  description = "Policy to allow CloudFront to access S3 bucket"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject"
      ],
      "Resource": [
        "${aws_s3_bucket.video_content.arn}/*"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "cloudfront_s3_access_attachment" {
  role       = aws_iam_role.cloudfront_s3_access_role.name
  policy_arn = aws_iam_policy.cloudfront_s3_access_policy.arn
}