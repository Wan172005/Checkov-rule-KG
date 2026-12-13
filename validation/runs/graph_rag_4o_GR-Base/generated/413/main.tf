provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "from_snapshot" {
  instance_class       = "db.t3.micro" # Specify the instance type
  snapshot_identifier  = "existing-snapshot-id" # Replace with your snapshot identifier
  allocated_storage    = 20 # Specify storage size
  engine               = "mysql" # Specify the database engine
  engine_version       = "8.0" # Specify the engine version
  username             = "admin" # Specify the master username
  password             = "securepassword123" # Specify the master password
  skip_final_snapshot  = true # Skip final snapshot on deletion
  publicly_accessible  = false # Ensure the database is not publicly accessible
  tags = {
    Name = "RDS-from-snapshot"
  }
}