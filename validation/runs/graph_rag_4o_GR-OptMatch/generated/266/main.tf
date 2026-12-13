# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a basic AWS IAM Virtual MFA Device
resource "aws_iam_virtual_mfa_device" "example" {
  virtual_mfa_device_name = "example-mfa-device" # Required: Name of the MFA device
  path                    = "/example-path/"     # Optional: Path for the MFA device

  tags = { # Optional: Tags for the resource
    Environment = "Development"
    Owner       = "TerraformUser"
  }
}