# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail instance with WordPress blueprint
resource "aws_lightsail_instance" "wordpress_instance" {
  name              = "wordpress-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "wordpress_5_8_0" # WordPress blueprint ID
  bundle_id         = "nano_2_0"        # Small instance bundle

  # Optional: Specify a key pair for SSH access
  key_pair_name = "my-key-pair"

  # Optional: Add tags for better organization
  tags = {
    Environment = "Production"
    Application = "WordPress"
  }
}

# Output the public IP address of the instance
output "wordpress_instance_public_ip" {
  value = aws_lightsail_instance.wordpress_instance.public_ip_address
  description = "The public IP address of the WordPress Lightsail instance"
}