provider "aws" {
  region = "us-east-1"
}

# Fetch the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] # Amazon
}

# Create an EC2 instance with specified CPU configuration
resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"

  # Set CPU options
  cpu_core_count       = 2
  cpu_threads_per_core = 2

  tags = {
    Name = "AmazonLinux2Instance"
  }
}