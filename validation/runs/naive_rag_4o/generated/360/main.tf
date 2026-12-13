provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID

  add_on {
    type          = "AutoSnapshot"
    snapshot_time = "00:00" # Daily snapshot time in UTC
    status        = "Enabled"
  }

  tags = {
    Environment = "Production"
    Project     = "LightsailAutoSnapshot"
  }
}