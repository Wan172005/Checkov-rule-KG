provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "from_snapshot" {
  identifier                  = "restored-db-instance"
  snapshot_identifier         = "rds:your-snapshot-id" # Replace with your snapshot ID
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  engine                      = "mysql"
  engine_version              = "5.7"
  username                    = "admin"
  password                    = "securepassword123"
  publicly_accessible         = false
  storage_encrypted           = true
  backup_retention_period     = 7
  skip_final_snapshot         = true
  db_subnet_group_name        = "default" # Replace with your DB subnet group if needed

  tags = {
    Name = "RestoredDBInstance"
  }
}

output "db_instance_endpoint" {
  value = aws_db_instance.from_snapshot.endpoint
}

output "db_instance_arn" {
  value = aws_db_instance.from_snapshot.arn
}