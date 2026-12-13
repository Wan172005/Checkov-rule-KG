provider "aws" {
  region = "us-east-1"
}

# Create an RDS MySQL instance
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydatabase"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  publicly_accessible  = false
  storage_type         = "gp2"
  backup_retention_period = 7
  apply_immediately    = true
}

# Create a snapshot of the RDS instance
resource "aws_db_snapshot" "mysql_snapshot" {
  db_instance_identifier = aws_db_instance.mysql_instance.id
  db_snapshot_identifier = "mysql-instance-snapshot"
}