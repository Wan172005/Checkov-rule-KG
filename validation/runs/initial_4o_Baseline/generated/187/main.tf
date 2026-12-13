provider "aws" {
  region = "us-east-1" // Specify your desired region
}

data "aws_ami" "latest_amazon_linux_2" {
  most_recent = true

  owners = ["137112412989"] // The owner ID for Amazon Linux
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] // AMI filter for Amazon Linux 2
  }
}

output "latest_amazon_linux_2_ami" {
  value = data.aws_ami.latest_amazon_linux_2.id
}