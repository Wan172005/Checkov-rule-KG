provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "video_streaming_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "video_streaming_vpc"
  }
}

resource "aws_subnet" "video_streaming_subnet" {
  vpc_id     = aws_vpc.video_streaming_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "video_streaming_subnet"
  }
}

resource "aws_internet_gateway" "video_streaming_ig" {
  vpc_id = aws_vpc.video_streaming_vpc.id

  tags = {
    Name = "video_streaming_ig"
  }
}

resource "aws_route_table" "video_streaming_route_table" {
  vpc_id = aws_vpc.video_streaming_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.video_streaming_ig.id
  }

  tags = {
    Name = "video_streaming_route_table"
  }
}

resource "aws_route_table_association" "video_streaming_association" {
  subnet_id      = aws_subnet.video_streaming_subnet.id
  route_table_id = aws_route_table.video_streaming_route_table.id
}

resource "aws_security_group" "video_streaming_sg" {
  vpc_id = aws_vpc.video_streaming_vpc.id
  name   = "video_streaming_sg"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "video_streaming_sg"
  }
}

resource "aws_launch_configuration" "video_streaming_lc" {
  name          = "video_streaming_lc"
  image_id     = "ami-0c55b159cbfafe01e" # Example AMI ID
  instance_type = "t2.micro"
  security_groups = [aws_security_group.video_streaming_sg.id]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "video_streaming_asg" {
  launch_configuration = aws_launch_configuration.video_streaming_lc.id
  min_size            = 2
  max_size            = 5
  desired_capacity    = 2
  vpc_zone_identifier = [aws_subnet.video_streaming_subnet.id]

  tag {
    key                 = "Name"
    value               = "video_streaming_instance"
    propagate_at_launch = true
  }
}

resource "aws_elb" "video_streaming_elb" {
  name               = "video-streaming-elb"
  availability_zones = ["us-east-1a"]
  security_groups    = [aws_security_group.video_streaming_sg.id]

  listener {
    instance_port     = 80
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }

  health_check {
    target              = "HTTP:80/"
    interval            = 30
    timeout             = 5
    healthy_threshold  = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "video_streaming_elb"
  }
}

resource "aws_route53_zone" "video_streaming_zone" {
  name = "videostreamingexample.com"

  tags = {
    Name = "video_streaming_zone"
  }
}

resource "aws_route53_record" "video_streaming_record" {
  zone_id = aws_route53_zone.video_streaming_zone.zone_id
  name     = "www"
  type     = "A"
  alias {
    name                   = aws_elb.video_streaming_elb.dns_name
    zone_id                = aws_elb.video_streaming_elb.zone_id
    evaluate_target_health = true
  }
}