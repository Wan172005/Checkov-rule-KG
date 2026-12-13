provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "video_streaming_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "video_streaming_subnet" {
  vpc_id            = aws_vpc.video_streaming_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_security_group" "video_streaming_sg" {
  vpc_id = aws_vpc.video_streaming_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_launch_configuration" "video_streaming_lc" {
  name          = "video-streaming-lc"
  image_id     = "ami-0abcd1234abcd1234" 
  instance_type = "t2.micro"
  security_groups = [aws_security_group.video_streaming_sg.id]
}

resource "aws_auto_scaling_group" "video_streaming_asg" {
  launch_configuration = aws_launch_configuration.video_streaming_lc.id
  min_size            = 2
  max_size            = 5
  desired_capacity    = 3
  vpc_zone_identifier = [aws_subnet.video_streaming_subnet.id]

  tag {
    key                 = "Name"
    value               = "video-streaming-instance"
    propagate_at_launch = true
  }
}

resource "aws_elb" "video_streaming_elb" {
  name               = "video-streaming-elb"
  availability_zones = ["us-east-1a"]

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
    unhealthy_threshold = 2
    healthy_threshold   = 2
  }

  instances = aws_auto_scaling_group.video_streaming_asg.ids
}