provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "optimized_db" {
  allocated_storage    = 20
  db_name              = "optimizeddb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.medium"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  apply_immediately    = true
  iops                 = 1000
  storage_type         = "io1"
  skip_final_snapshot  = true

  # Maintenance window for updates
  maintenance_window = "Mon:00:00-Mon:03:00"

  # Tags for resource identification
  tags = {
    Environment = "Production"
    Project     = "DatabaseOptimization"
  }
}