provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_user" "test_user" {
  name = "test_user"
}

resource "aws_iam_virtual_mfa_device" "test_mfa" {
  user = aws_iam_user.test_user.name
  virtual_mfa_device_name = "test-user-mfa"

  # Specify the path in which the MFA device will be stored
  path = "/"
}

output "mfa_device_serial_number" {
  value = aws_iam_virtual_mfa_device.test_mfa.serial_number
}