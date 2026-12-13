provider "aws" {
  region = "us-east-1"
  alias  = "us_east"
}

provider "aws" {
  region = "eu-west-1"
  alias  = "eu_west"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# VPCs
resource "aws_vpc" "us_east" {
  provider    = aws.us_east
  cidr_block  = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "us-east-vpc"
  }
}

resource "aws_vpc" "eu_west" {
  provider    = aws.eu_west
  cidr_block  = "10.1.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "eu-west-vpc"
  }
}

# Subnets
resource "aws_subnet" "us_east" {
  provider   = aws.us_east
  vpc_id     = aws_vpc.us_east.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "us-east-subnet"
  }
}

resource "aws_subnet" "eu_west" {
  provider   = aws.eu_west
  vpc_id     = aws_vpc.eu_west.id
  cidr_block = "10.1.1.0/24"

  tags = {
    Name = "eu-west-subnet"
  }
}

# RDS Instances
resource "aws_db_instance" "us_east" {
  provider            = aws.us_east
  identifier          = "main_db_us_east"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  db_subnet_group_name = aws_subnet.us_east.id
  publicly_accessible = false
  multi_az            = false

  tags = {
    Name = "main_db_us_east"
  }
}

resource "aws_db_instance" "eu_west" {
  provider            = aws.eu_west
  identifier          = "main_db_eu_west"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  db_subnet_group_name = aws_subnet.eu_west.id
  publicly_accessible = false
  multi_az            = false

  tags = {
    Name = "main_db_eu_west"
  }
}

# S3 Buckets for Elastic Beanstalk Application Versions
resource "aws_s3_bucket" "us_east" {
  provider = aws.us_east
  bucket   = "myapp-us-east-bucket"

  tags = {
    Name = "myapp-us-east-bucket"
  }
}

resource "aws_s3_bucket" "eu_west" {
  provider = aws.eu_west
  bucket   = "myapp-eu-west-bucket"

  tags = {
    Name = "myapp-eu-west-bucket"
  }
}

# Elastic Beanstalk Applications
resource "aws_elastic_beanstalk_application" "us_east" {
  provider    = aws.us_east
  name        = "myapp_us_east"
  description = "Elastic Beanstalk Application in us-east-1"
}

resource "aws_elastic_beanstalk_application" "eu_west" {
  provider    = aws.eu_west
  name        = "myapp_eu_west"
  description = "Elastic Beanstalk Application in eu-west-1"
}

# Elastic Beanstalk Application Versions
resource "aws_elastic_beanstalk_application_version" "us_east" {
  provider    = aws.us_east
  name        = "v1"
  application = aws_elastic_beanstalk_application.us_east.name
  bucket      = aws_s3_bucket.us_east.id
  key         = "app-v1.zip"
}

resource "aws_elastic_beanstalk_application_version" "eu_west" {
  provider    = aws.eu_west
  name        = "v1"
  application = aws_elastic_beanstalk_application.eu_west.name
  bucket      = aws_s3_bucket.eu_west.id
  key         = "app-v1.zip"
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "us_east" {
  provider            = aws.us_east
  name                = "myenv_us_east"
  application         = aws_elastic_beanstalk_application.us_east.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.2 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.us_east.name
}

resource "aws_elastic_beanstalk_environment" "eu_west" {
  provider            = aws.eu_west
  name                = "myenv_eu_west"
  application         = aws_elastic_beanstalk_application.eu_west.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.2 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.eu_west.name
}

# Route 53 Records
resource "aws_route53_record" "us_east" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "us-east-1.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.us_east.endpoint_url]
}

resource "aws_route53_record" "eu_west" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "eu-west-1.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.eu_west.endpoint_url]
}