provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
}

# S3 Buckets for Application Versions
resource "aws_s3_bucket" "app_bucket_us_east" {
  provider = aws.us_east_1
  bucket   = "myapp-us-east-bucket"
}

resource "aws_s3_bucket" "app_bucket_eu_west" {
  provider = aws.eu_west_1
  bucket   = "myapp-eu-west-bucket"
}

# Elastic Beanstalk Applications
resource "aws_elastic_beanstalk_application" "myapp_us_east" {
  provider    = aws.us_east_1
  name        = "myapp_us_east"
  description = "Elastic Beanstalk application in us-east-1"
}

resource "aws_elastic_beanstalk_application" "myapp_eu_west" {
  provider    = aws.eu_west_1
  name        = "myapp_eu_west"
  description = "Elastic Beanstalk application in eu-west-1"
}

# Elastic Beanstalk Application Versions
resource "aws_s3_object" "app_version_us_east" {
  provider = aws.us_east_1
  bucket   = aws_s3_bucket.app_bucket_us_east.id
  key      = "app-version.zip"
  source   = "path/to/app-version.zip"
}

resource "aws_s3_object" "app_version_eu_west" {
  provider = aws.eu_west_1
  bucket   = aws_s3_bucket.app_bucket_eu_west.id
  key      = "app-version.zip"
  source   = "path/to/app-version.zip"
}

resource "aws_elastic_beanstalk_application_version" "app_version_us_east" {
  provider    = aws.us_east_1
  name        = "v1"
  application = aws_elastic_beanstalk_application.myapp_us_east.name
  bucket      = aws_s3_bucket.app_bucket_us_east.id
  key         = aws_s3_object.app_version_us_east.key
}

resource "aws_elastic_beanstalk_application_version" "app_version_eu_west" {
  provider    = aws.eu_west_1
  name        = "v1"
  application = aws_elastic_beanstalk_application.myapp_eu_west.name
  bucket      = aws_s3_bucket.app_bucket_eu_west.id
  key         = aws_s3_object.app_version_eu_west.key
}

# RDS Databases
resource "aws_db_instance" "main_db_us_east" {
  provider            = aws.us_east_1
  identifier          = "main_db_us_east"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
}

resource "aws_db_instance" "main_db_eu_west" {
  provider            = aws.eu_west_1
  identifier          = "main_db_eu_west"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "myenv_us_east" {
  provider            = aws.us_east_1
  name                = "myenv_us_east"
  application         = aws_elastic_beanstalk_application.myapp_us_east.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version_us_east.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_HOSTNAME"
    value     = aws_db_instance.main_db_us_east.address
  }
}

resource "aws_elastic_beanstalk_environment" "myenv_eu_west" {
  provider            = aws.eu_west_1
  name                = "myenv_eu_west"
  application         = aws_elastic_beanstalk_application.myapp_eu_west.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version_eu_west.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_HOSTNAME"
    value     = aws_db_instance.main_db_eu_west.address
  }
}

# Route 53 Hosted Zone and Records
resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_route53_record" "us_east_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "us-east-1.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.myenv_us_east.endpoint_url]
}

resource "aws_route53_record" "eu_west_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "eu-west-1.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.myenv_eu_west.endpoint_url]
}