provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "example" {
  allocated_storage    = 20
  max_allocated_storage = 100
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t3.micro"
  name               = "exampledb"
  username           = "dbadmin"
  password           = "Password123!"
  storage_type       = "gp3"
  skip_final_snapshot = true

  tags = {
    Name = "example-db-instance"
  }
}

resource "aws_db_subnet_group" "example" {
  name       = "example-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0abcdef123456789"]

  tags = {
    Name = "example-db-subnet-group"
  }
}

resource "aws_security_group" "example" {
  name_prefix = "example-db-sg-"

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
    Name = "example-db-sg"
  }
}

resource "aws_db_instance" "example" {
  identifier              = "example-instance"
  db_subnet_group_name    = aws_db_subnet_group.example.name
  vpc_security_group_ids   = [aws_security_group.example.id]

  depends_on = [aws_db_subnet_group.example, aws_security_group.example]
}