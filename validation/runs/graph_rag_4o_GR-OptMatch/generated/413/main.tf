provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "from_snapshot" {
  instance_class       = "db.t3.micro" # Specify the instance type
  snapshot_identifier  = "existing-snapshot-id" # Replace with your snapshot ID
  allocated_storage    = 20 # Optional, specify storage size
  engine               = "mysql" # Specify the database engine
  engine_version       = "8.0" # Specify the engine version
  username             = "admin" # Database master username
  password             = "securepassword" # Database master password
  publicly_accessible  = false # Set to true if the database should be publicly accessible
  skip_final_snapshot  = true # Skip final snapshot on deletion
  tags = {
    Name = "RDS-from-snapshot"
  }
}