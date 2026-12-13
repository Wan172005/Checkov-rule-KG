provider "aws" {
  region = "us-east-1"
}

resource "aws_eip" "lb_eip" {
  count = 2
}

resource "aws_security_group" "lb_sg" {
  name        = "lb_security_group"
  description = "Allow HTTP and HTTPS traffic"
  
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
}

resource "aws_lb" "example_lb" {
  name               = "example-load-balancer"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  enable_deletion_protection = false

  dynamic "subnet_mapping" {
    for_each = aws_eip.lb_eip
    content {
      allocation_id = subnet_mapping.value.id
      subnet_id     = "<your_subnet_id_here>" 
    }
  }
  
  access_logs {
    bucket  = "<your_bucket_name>"
    enabled = true
  }
}

output "eip_addresses" {
  value = aws_eip.lb_eip[*].public_ip
}