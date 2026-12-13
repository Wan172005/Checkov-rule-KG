provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Pattern for Amazon Linux 2 AMIs
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"] # Ensure the AMI is HVM (Hardware Virtual Machine)
  }

  owners = ["137112412989"] # Amazon's official account ID
}

output "latest_amazon_linux_2_ami_id" {
  value = data.aws_ami.amazon_linux_2.id
  description = "The ID of the latest Amazon Linux 2 AMI"
}