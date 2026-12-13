provider "aws" {
  region = "us-west-2"
}

resource "aws_kms_key" "db_kms_key" {
  description = "KMS key for RDS database encryption"
}

resource "aws_secretsmanager_secret" "db_password_secret" {
  name        = "db-master-password"
  description = "Secret for the database master password"
}

resource "aws_secretsmanager_secret_version" "db_password_version" {
  secret_id     = aws_secretsmanager_secret.db_password_secret.id
  secret_string = jsonencode({ password = "SuperSecretPassword123!" })
}

resource "aws_db_instance" "default" {
  identifier            = "my-database"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t2.micro"
  allocated_storage     = 20
  storage_encrypted     = true
  kms_key_id           = aws_kms_key.db_kms_key.id
  username             = "admin"
  password             = aws_secretsmanager_secret_version.db_password_version.secret_string["password"]
  db_name              = "mydb"
  publicly_accessible   = false
  subnet_group_name    = aws_db_subnet_group.default.name
}

resource "aws_db_subnet_group" "default" {
  name        = "my-db-subnet-group"
  subnet_ids  = [aws_subnet.default.id]
  description = "Subnet group for the database"
}

resource "aws_subnet" "default" {
  vpc_id     = aws_vpc.default.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_vpc" "default" {
  cidr_block = "10.0.0.0/16"
}