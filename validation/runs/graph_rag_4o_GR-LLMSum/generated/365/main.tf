provider "aws" {
  region = "us-east-1" # Ensure this is a supported Lightsail region
}

# Create a new Lightsail Key Pair
resource "aws_lightsail_key_pair" "example_key_pair" {
  name = "example-lightsail-key"
}

# Create a new Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a" # Replace with a valid AZ for Lightsail
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_3_0" # Replace with a valid bundle ID
  key_pair_name     = aws_lightsail_key_pair.example_key_pair.name

  tags = {
    Environment = "Development"
    Project     = "LightsailExample"
  }
}