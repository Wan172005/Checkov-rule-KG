provider "aws" {
  region = "us-east-1"
}

resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

resource "aws_security_group" "public_access" {
  name        = "public-access-sg"
  description = "Allow public access to RDS instance"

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

resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0.28"
  instance_class       = "db.t2.micro"
  db_name              = "mydatabase"
  username             = "admin"
  password             = random_password.db_password.result
  publicly_accessible  = true
  vpc_security_group_ids = [aws_security_group.public_access.id]
  backup_retention_period = 7
  skip_final_snapshot  = false
  final_snapshot_identifier = "final-snapshot-${var.db_instance_identifier}"

  tags = {
    Name = "MySQLInstance"
  }
}

variable "db_instance_identifier" {
  default = "mysql-instance"
}