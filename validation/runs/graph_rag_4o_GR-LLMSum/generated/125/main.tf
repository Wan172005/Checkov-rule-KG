provider "aws" {
  region = "us-west-2" # Specify the AWS region
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Filter for Amazon Linux 2 AMIs
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"] # Ensure the AMI uses HVM virtualization
  }

  owners = ["137112412989"] # Amazon's owner ID
}

output "latest_amazon_linux_2_ami_id" {
  value = data.aws_ami.amazon_linux_2.id
  description = "The ID of the latest Amazon Linux 2 AMI"
}