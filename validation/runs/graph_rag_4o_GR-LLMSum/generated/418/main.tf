terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "managed_password_db" {
  allocated_storage           = 20
  db_name                     = "exampledb"
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.t3.micro"
  manage_master_user_password = true
  username                    = "admin"
  parameter_group_name        = "default.mysql8.0"

  tags = {
    Name        = "ManagedPasswordDB"
    Environment = "Production"
  }
}