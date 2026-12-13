# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# RDS MySQL Instance
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20                     # Storage size in GB
  db_name              = "mydatabase"           # Name of the database
  engine               = "mysql"                # Database engine
  engine_version       = "8.0"                  # MySQL version
  instance_class       = "db.t3.micro"          # Instance type
  username             = "admin"                # Master username
  password             = "securepassword123"    # Master password
  apply_immediately    = true                   # Apply changes immediately
  skip_final_snapshot  = true                   # Skip final snapshot on deletion

  # Optional: Tags for resource identification
  tags = {
    Name = "MySQLInstance"
    Environment = "Development"
  }
}