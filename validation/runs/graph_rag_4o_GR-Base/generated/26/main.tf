provider "aws" {
  region = "us-west-2"
}

# IAM Role for Elastic Beanstalk EC2 Instances
resource "aws_iam_role" "eb_ec2_role" {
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

resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}

# Shared RDS Database
resource "aws_db_instance" "shared_db" {
  allocated_storage    = 20
  db_name              = "myapp_db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  publicly_accessible  = false
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name = "myapp"
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "blue_env" {
  name                = "blue"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.shared_db.address
  }
}

resource "aws_elastic_beanstalk_environment" "green_env" {
  name                = "green"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.shared_db.address
  }
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "main_zone" {
  name = "example.com"
}

# Route 53 Health Checks
resource "aws_route53_health_check" "blue_health_check" {
  type = "HTTP"
  resource_path = "/health"
  fully_qualified_domain_name = "blue.example.com"
}

resource "aws_route53_health_check" "green_health_check" {
  type = "HTTP"
  resource_path = "/health"
  fully_qualified_domain_name = "green.example.com"
}

# Route 53 DNS Records with Failover Routing
resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.main_zone.id
  name    = "blue.example.com"
  type    = "A"
  ttl     = 60
  set_identifier = "blue"
  failover_routing_policy {
    type = "PRIMARY"
    health_check_id = aws_route53_health_check.blue_health_check.id
  }
}

resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.main_zone.id
  name    = "green.example.com"
  type    = "A"
  ttl     = 60
  set_identifier = "green"
  failover_routing_policy {
    type = "SECONDARY"
    health_check_id = aws_route53_health_check.green_health_check.id
  }
}