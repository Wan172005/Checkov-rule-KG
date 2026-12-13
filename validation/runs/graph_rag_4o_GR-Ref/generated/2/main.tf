provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "main-vpc"
  }
}

# Create Subnets
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"

  tags = {
    Name = "subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"

  tags = {
    Name = "subnet-b"
  }
}

# Create EC2 Instances
resource "aws_instance" "web" {
  ami           = "ami-005e54dee72cc1d00" # Example AMI for us-west-2
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_a.id

  tags = {
    Name = "web-instance"
  }
}

resource "aws_instance" "web_backup" {
  ami           = "ami-005e54dee72cc1d00" # Example AMI for us-west-2
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_b.id

  tags = {
    Name = "web-backup-instance"
  }
}

# Create an Elastic Load Balancer
resource "aws_elb" "main" {
  name               = "main-elb"
  subnets            = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  cross_zone_load_balancing = true
  connection_draining         = true
  connection_draining_timeout = 300
  idle_timeout                = 400

  listener {
    instance_port     = 80
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    target              = "HTTP:80/"
    interval            = 30
  }

  instances = [aws_instance.web.id, aws_instance.web_backup.id]

  tags = {
    Name = "main-elb"
  }
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"

  tags = {
    Name = "primary-zone"
  }
}

# Create a Route 53 Record pointing to the ELB
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"

  alias {
    name                   = aws_elb.main.dns_name
    zone_id                = aws_elb.main.zone_id
    evaluate_target_health = true
  }
}