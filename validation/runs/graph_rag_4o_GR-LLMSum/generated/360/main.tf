provider "aws" {
  region = "us-east-1" # Ensure this region supports Lightsail
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a" # Replace with a valid AZ
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0" # Replace with a valid bundle ID

  # Enable Auto Snapshots
  add_on {
    type          = "AutoSnapshot"
    snapshot_time = "03:00" # UTC time for snapshots
    status        = "Enabled"
  }

  tags = {
    Environment = "Production"
    Project     = "LightsailAutoSnapshot"
  }
}