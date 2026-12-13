provider "aws" {
  region = "us-east-1" # Ensure this region supports Lightsail
}

resource "aws_lightsail_instance" "example" {
  name              = "lightsail-instance"
  availability_zone = "us-east-1a" # Replace with a valid AZ for Lightsail
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0" # Replace with a valid bundle ID

  add_on {
    type          = "AutoSnapshot"
    snapshot_time = "03:00" # Time in UTC for the snapshot
    status        = "Enabled"
  }

  tags = {
    Environment = "Production"
    Project     = "LightsailAutoSnapshot"
  }
}