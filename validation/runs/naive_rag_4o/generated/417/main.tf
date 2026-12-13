provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "example" {
  identifier              = "example-db-instance"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  max_allocated_storage   = 100
  storage_type            = "gp2"
  username                = "admin"
  password                = "password123"
  db_name                 = "exampledb"
  publicly_accessible     = false
  skip_final_snapshot     = true

  tags = {
    Name = "example-db-instance"
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name = "rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_monitoring_policy_attachment" {
  role       = aws_iam_role.rds_monitoring_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_instance" "example_with_monitoring" {
  identifier              = "example-db-instance-monitoring"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  max_allocated_storage   = 100
  storage_type            = "gp2"
  username                = "admin"
  password                = "password123"
  db_name                 = "exampledb"
  publicly_accessible     = false
  skip_final_snapshot     = true
  monitoring_role_arn     = aws_iam_role.rds_monitoring_role.arn
  monitoring_interval     = 60

  tags = {
    Name = "example-db-instance-monitoring"
  }
}

variable "region" {
  default = "us-east-1"
}

output "db_instance_endpoint" {
  value = aws_db_instance.example.endpoint
}

output "db_instance_monitoring_endpoint" {
  value = aws_db_instance.example_with_monitoring.endpoint
}