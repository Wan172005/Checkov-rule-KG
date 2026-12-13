provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "static_website_bucket" {
  bucket = "my-static-website-bucket-123456" # Replace with a unique bucket name
  acl    = "public-read"

  website {
    index_document = "index.html"
  }

  tags = {
    Name        = "Static Website Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_object" "index_html" {
  bucket = aws_s3_bucket.static_website_bucket.bucket
  key    = "index.html"
  source = "${path.module}/index.html" # Ensure that index.html is in the same directory as the .tf file
  acl    = "public-read"
}

output "website_url" {
  value = aws_s3_bucket.static_website_bucket.website_endpoint
}