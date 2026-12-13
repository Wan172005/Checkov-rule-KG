provider "aws" {
  region = "us-west-2"
}

# IAM Role for EC2 Instances
resource "aws_iam_role" "eb_ec2_profile" {
  name               = "eb_ec2_profile"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

# Shared RDS Database
resource "aws_db_instance" "myapp_db" {
  identifier              = "myapp-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "myapp_db"
  publicly_accessible     = false
  skip_final_snapshot     = true
  apply_immediately       = true
}

# Security Group for EC2 Instances
resource "aws_security_group" "blue_green_sg" {
  name        = "blue-green-sg"
  description = "Allow HTTP and MySQL access"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3306
    to_port     = 3306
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

# EC2 Instances for Blue and Green Environments
resource "aws_instance" "blue" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  security_groups = [aws_security_group.blue_green_sg.name]
  tags = {
    Name = "blue-environment"
  }
}

resource "aws_instance" "green" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  security_groups = [aws_security_group.blue_green_sg.name]
  tags = {
    Name = "green-environment"
  }
}

# Route 53 Health Checks
resource "aws_route53_health_check" "blue_health_check" {
  type = "HTTP"
  resource_path = "/"
  fqdn = aws_instance.blue.public_dns
}

resource "aws_route53_health_check" "green_health_check" {
  type = "HTTP"
  resource_path = "/"
  fqdn = aws_instance.green.public_dns
}

# Route 53 Failover Records
resource "aws_route53_record" "blue_record" {
  zone_id = "Z3M3LMPEXAMPLE" # Replace with your Route 53 Hosted Zone ID
  name    = "blue.myapp.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.blue.public_ip]

  set_identifier = "blue"
  failover_routing_policy {
    type = "PRIMARY"
    health_check_id = aws_route53_health_check.blue_health_check.id
  }
}

resource "aws_route53_record" "green_record" {
  zone_id = "Z3M3LMPEXAMPLE" # Replace with your Route 53 Hosted Zone ID
  name    = "green.myapp.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.green.public_ip]

  set_identifier = "green"
  failover_routing_policy {
    type = "SECONDARY"
    health_check_id = aws_route53_health_check.green_health_check.id
  }
}