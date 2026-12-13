provider "aws" {
  region = "us-east-1"
}

resource "aws_db_subnet_group" "airbyte_subnet_group" {
  name       = "airbyte-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]

  tags = {
    Name = "airbyte-subnet-group"
  }
}

resource "aws_db_instance" "airbyte_postgres" {
  identifier              = "airbyte-postgres-instance"
  allocated_storage        = 20
  engine                 = "postgres"
  engine_version          = "15"
  instance_class          = "db.t3.micro"
  db_subnet_group_name    = aws_db_subnet_group.airbyte_subnet_group.name
  publicly_accessible      = true
  username                = "airbyteuser"
  password                = "P@ssw0rd123"
  db_name                 = "airbytedb"
  skip_final_snapshot     = true
  apply_immediately       = true

  tags = {
    Name = "Airbyte PostgreSQL Instance"
  }
}

resource "aws_security_group" "airbyte_sg" {
  name        = "airbyte-sg"
  description = "Allow access to Airbyte PostgreSQL"

  ingress {
    from_port   = 5432
    to_port     = 5432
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

resource "aws_security_group_rule" "allow_postgres_access" {
  type              = "ingress"
  from_port         = 5432
  to_port           = 5432
  protocol          = "tcp"
  security_group_id = aws_security_group.airbyte_sg.id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_db_instance_role_association" "airbyte_association" {
  db_instance_identifier = aws_db_instance.airbyte_postgres.id
  feature_name           = "S3_INTEGRATION"
  role_arn               = aws_iam_role.airbyte_role.arn
}

resource "aws_iam_role" "airbyte_role" {
  name = "airbyte-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "rds.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}