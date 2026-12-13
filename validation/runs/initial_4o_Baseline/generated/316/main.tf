provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "video_content" {
  bucket = "my-video-content-bucket-123456"
  acl    = "private"
  
  versioning {
    enabled = true
  }
}

resource "aws_s3_bucket_policy" "video_content_policy" {
  bucket = aws_s3_bucket.video_content.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.video_content.arn}/*"
        Condition = {
          "StringEquals" = {
            "aws:UserAgent" = "MyVideoPlayer"
          }
        }
      },
    ]
  })
}

resource "aws_cloudfront_distribution" "video_distribution" {
  origin {
    domain_name = aws_s3_bucket.video_content.bucket_regional_domain_name
    origin_id   = "S3Origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.video_identity.id
    }
  }

  default_cache_behavior {
    target_origin_id = "S3Origin"

    forwarded_values {
      query_string = false
    }

    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    min_ttl               = 0
    default_ttl           = 86400
    max_ttl               = 31536000
  }

  enabled             = true
  price_class         = "PriceClass_All"

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

resource "aws_cloudfront_origin_access_identity" "video_identity" {
  comment = "CloudFront Origin Access Identity for S3 Bucket"
}