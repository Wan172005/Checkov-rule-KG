provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "primary" {
  identifier       = "primary-db-instance"
  engine          = "mysql"
  instance_class   = "db.t3.micro"
  allocated_storage = 20
  username         = "admin"
  password         = "AdminPass123!"
  db_name          = "mydb"
  skip_final_snapshot = true
}

resource "aws_db_instance" "replica" {
  identifier       = "replica-db-instance"
  engine          = aws_db_instance.primary.engine
  instance_class   = aws_db_instance.primary.instance_class
  allocated_storage = aws_db_instance.primary.allocated_storage
  username         = aws_db_instance.primary.username
  password         = aws_db_instance.primary.password
  db_name          = aws_db_instance.primary.db_name
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.id
}