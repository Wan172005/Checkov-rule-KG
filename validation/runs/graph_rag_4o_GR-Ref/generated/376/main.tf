provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail bucket
resource "aws_lightsail_bucket" "example" {
  name      = "example-bucket"
  bundle_id = "small_1_0"

  tags = {
    Environment = "Production"
    Project     = "LightsailCertificateExample"
  }
}

# Create a Lightsail distribution with a certificate name
resource "aws_lightsail_distribution" "example" {
  name      = "example-distribution"
  bundle_id = "small_1_0"

  # Origin configuration using the Lightsail bucket
  origin {
    name        = aws_lightsail_bucket.example.name
    region_name = "us-east-1"
  }

  # Default cache behavior
  default_cache_behavior {
    behavior = "cache"
  }

  # Optional: Specify a certificate name (placeholder)
  certificate_name = "example-certificate"

  tags = {
    Environment = "Production"
    Project     = "LightsailCertificateExample"
  }
}

# Create a Lightsail key pair (optional, for secure access to instances)
resource "aws_lightsail_key_pair" "example" {
  name = "example-key-pair"

  tags = {
    Environment = "Production"
    Project     = "LightsailCertificateExample"
  }
}