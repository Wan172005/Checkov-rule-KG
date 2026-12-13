provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "wordpress_instance" {
  name              = "wordpress-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "wordpress" # WordPress blueprint ID
  bundle_id         = "nano_2_0"  # Example bundle ID for performance specifications

  tags = {
    Environment = "Production"
    Application = "WordPress"
  }
}