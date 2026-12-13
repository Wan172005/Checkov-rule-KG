provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_virtual_mfa_device" "example" {
  virtual_mfa_device_name = "example-mfa-device"
  path                    = "/security/"
  
  tags = {
    Environment = "Production"
    Owner       = "Admin"
  }
}