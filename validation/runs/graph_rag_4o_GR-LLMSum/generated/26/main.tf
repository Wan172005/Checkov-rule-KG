provider "aws" {
  region = "us-west-2"
}

# VPC and Networking
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "main-vpc"
  }
}

resource "aws_subnet" "blue" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  tags = {
    Name = "blue-subnet"
  }
}

resource "aws_subnet" "green" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  tags = {
    Name = "green-subnet"
  }
}

resource "aws_security_group" "rds" {
  vpc_id = aws_vpc.main.id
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
  tags = {
    Name = "rds-sg"
  }
}

# Shared RDS Database
resource "aws_rds_cluster" "myapp_db" {
  cluster_identifier        = "myapp-db-cluster"
  engine                    = "aurora-mysql"
  master_username           = "admin"
  master_password           = "securepassword123"
  db_subnet_group_name      = aws_db_subnet_group.main.name
  vpc_security_group_ids    = [aws_security_group.rds.id]
  backup_retention_period   = 7
  preferred_backup_window   = "07:00-09:00"
  storage_encrypted         = true
  tags = {
    Name = "myapp-db"
  }
}

resource "aws_db_subnet_group" "main" {
  name       = "main-db-subnet-group"
  subnet_ids = [aws_subnet.blue.id, aws_subnet.green.id]
  tags = {
    Name = "main-db-subnet-group"
  }
}

# IAM Instance Profile
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# EC2 Instances for Blue and Green Environments
resource "aws_instance" "blue" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.blue.id
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
  tags = {
    Name = "blue-environment"
  }
}

resource "aws_instance" "green" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.green.id
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
  tags = {
    Name = "green-environment"
  }
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = "example.com"
}

# Health Checks
resource "aws_route53_health_check" "blue" {
  type = "HTTP"
  resource_path = "/"
  fqdn = "blue.example.com"
  port = 80
}

resource "aws_route53_health_check" "green" {
  type = "HTTP"
  resource_path = "/"
  fqdn = "green.example.com"
  port = 80
}

# Route 53 Records
resource "aws_route53_record" "blue" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "blue.example.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.blue.public_ip]
  health_check_id = aws_route53_health_check.blue.id
}

resource "aws_route53_record" "green" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "green.example.com"
  type    = "A"
  ttl     = 60
  records = [aws_instance.green.public_ip]
  health_check_id = aws_route53_health_check.green.id
}

resource "aws_route53_record" "failover" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "A"
  set_identifier = "blue"
  failover_routing_policy {
    type = "PRIMARY"
  }
  records = [aws_instance.blue.public_ip]
}

resource "aws_route53_record" "failover_secondary" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "A"
  set_identifier = "green"
  failover_routing_policy {
    type = "SECONDARY"
  }
  records = [aws_instance.green.public_ip]
}