provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"] # Filter for AMIs owned by Amazon

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Amazon Linux 2 AMI pattern
  }
}

resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.medium" # Instance type that supports CPU options

  cpu_options {
    core_count       = 2
    threads_per_core = 2
  }

  tags = {
    Name = "AmazonLinux2Instance"
  }
}

output "instance_id" {
  value = aws_instance.example.id
}

output "ami_id" {
  value = data.aws_ami.amazon_linux_2.id
}