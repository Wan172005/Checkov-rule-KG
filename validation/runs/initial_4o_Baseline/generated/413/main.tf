provider "aws" {
  region = "us-east-1"
}

variable "db_snapshot_identifier" {
  description = "The identifier for the DB snapshot to restore from."
  type        = string
  default     = "your-snapshot-id"
}

resource "aws_db_instance" "my_db_instance" {
  identifier              = "my-db-instance"
  engine                 = "mysql"
  instance_class         = "db.t2.micro"
  db_snapshot_identifier  = var.db_snapshot_identifier
  allocated_storage       = 20
  username               = "admin"
  password               = "yourpassword"
  skip_final_snapshot    = true

  tags = {
    Name = "MyDBInstance"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "db_security_group"
  description = "Security group for the database"
  vpc_id      = "your-vpc-id"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Change this to your desired CIDR
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance_role_association" "my_role_association" {
  db_instance_identifier = aws_db_instance.my_db_instance.id
  role_arn               = aws_iam_role.db_role.arn
}

resource "aws_iam_role" "db_role" {
  name               = "db_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

output "db_instance_endpoint" {
  value = aws_db_instance.my_db_instance.endpoint
}