provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-west-2a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_launch_template" "ec2_template" {
  name_prefix   = "ec2-launch-template-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  network_interfaces {
    associate_public_ip_address = true
    subnet_id                   = aws_subnet.public.id
  }

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["137112412989"] # Amazon's official account ID for Amazon Linux 2
}

resource "aws_ec2_fleet" "example_fleet" {
  launch_template_config {
    launch_template_id = aws_launch_template.ec2_template.id
    version            = "$Latest"
  }

  target_capacity_specification {
    total_target_capacity = 9
    on_demand_target_capacity = 5
    spot_target_capacity = 4
    default_target_capacity_type = "mix"
  }

  terminate_instances_with_expiration = true
  tag_specifications {
    resource_type = "instance"
    
    tags = {
      Name = "EC2FleetInstance"
    }
  }
}