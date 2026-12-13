provider "aws" {
  region = "us-west-2"
}

# Create IAM Role and Instance Profile
resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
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

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Shared RDS Database
resource "aws_db_instance" "myapp_db" {
  identifier              = "myapp-db-instance"
  allocated_storage       = 100
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.medium"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "myapp_db"
  multi_az                = true
  publicly_accessible     = false
  backup_retention_period = 7
  storage_encrypted       = true
  tags = {
    Name = "myapp_db"
  }
}

# EC2 Instances for Blue and Green Environments
resource "aws_instance" "blue_instance" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
  tags = {
    Name = "blue-environment"
  }
}

resource "aws_instance" "green_instance" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
  tags = {
    Name = "green-environment"
  }
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "example" {
  name = "example.com"
}

# Route 53 Health Checks
resource "aws_route53_health_check" "blue_health_check" {
  type = "HTTP"
  resource_path = "/health"
  fqdn = "blue.example.com"
}

resource "aws_route53_health_check" "green_health_check" {
  type = "HTTP"
  resource_path = "/health"
  fqdn = "green.example.com"
}

# Route 53 Records with Failover Routing Policy
resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "blue.example.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.blue_instance.public_ip]

  set_identifier = "blue"
  failover_routing_policy {
    type = "PRIMARY"
    health_check_id = aws_route53_health_check.blue_health_check.id
  }
}

resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "green.example.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.green_instance.public_ip]

  set_identifier = "green"
  failover_routing_policy {
    type = "SECONDARY"
    health_check_id = aws_route53_health_check.green_health_check.id
  }
}