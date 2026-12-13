provider "aws" {
  region = "us-east-1"
}

# Create a VPC using the AWS VPC module
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "3.18.0"

  name = "video-streaming-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.3.0/24", "10.0.4.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Name = "video-streaming-vpc"
  }
}

# Security group for EC2 instances
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-security-group"
  description = "Allow HTTP and SSH traffic"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ec2-security-group"
  }
}

# EC2 instances for video streaming servers
resource "aws_instance" "streaming_servers" {
  count         = 2
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  subnet_id     = module.vpc.public_subnets[count.index]
  security_groups = [aws_security_group.ec2_sg.name]

  tags = {
    Name = "streaming-server-${count.index}"
  }
}

# Load Balancer
resource "aws_lb" "video_streaming_lb" {
  name               = "video-streaming-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.ec2_sg.id]
  subnets            = module.vpc.public_subnets

  tags = {
    Name = "video-streaming-lb"
  }
}

# Load Balancer Target Group
resource "aws_lb_target_group" "video_streaming_tg" {
  name        = "video-streaming-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = module.vpc.vpc_id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "video-streaming-tg"
  }
}

# Register EC2 instances as targets in the target group
resource "aws_lb_target_group_attachment" "ec2_targets" {
  count            = 2
  target_group_arn = aws_lb_target_group.video_streaming_tg.arn
  target_id        = aws_instance.streaming_servers[count.index].id
  port             = 80
}

# Route53 Zone
resource "aws_route53_zone" "video_streaming_zone" {
  name = "videostreaming.com"

  tags = {
    Name = "video-streaming-zone"
  }
}

# Route53 Record pointing to the Load Balancer
resource "aws_route53_record" "video_streaming_record" {
  zone_id = aws_route53_zone.video_streaming_zone.zone_id
  name    = "www.videostreaming.com"
  type    = "A"
  alias {
    name                   = aws_lb.video_streaming_lb.dns_name
    zone_id                = aws_lb.video_streaming_lb.zone_id
    evaluate_target_health = true
  }
}

# Kinesis Video Stream
resource "aws_kinesis_video_stream" "video_stream" {
  name                    = "video-streaming-kinesis"
  data_retention_in_hours = 24
  media_type              = "video/h264"

  tags = {
    Name = "video-streaming-kinesis"
  }
}