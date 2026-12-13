provider "aws" {
  region = "us-east-1"
}

# Create a new Lightsail Key Pair
resource "aws_lightsail_key_pair" "example_key_pair" {
  name       = "example-lightsail-key"
  public_key = <<EOT
ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEAr1N1+examplekeymaterialhere+examplekeymaterialhere== user@example.com
EOT
  tags = {
    Environment = "Development"
    Project     = "LightsailInstance"
  }
}

# Create a new Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID
  key_pair_name     = aws_lightsail_key_pair.example_key_pair.name

  tags = {
    Environment = "Development"
    Project     = "LightsailInstance"
  }
}