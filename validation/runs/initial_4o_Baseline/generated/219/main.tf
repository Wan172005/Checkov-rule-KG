provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "my_mysql_instance" {
  allocated_storage    = 20
  storage_type       = "gp2"
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t3.micro"
  name               = "mydb"
  username           = "admin"
  password           = "Password123!"
  db_subnet_group_name = aws_db_subnet_group.my_subnet_group.name
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  skip_final_snapshot = true

  tags = {
    Name = "MySQLInstance"
  }
}

resource "aws_db_subnet_group" "my_subnet_group" {
  name       = "my-subnet-group"
  subnet_ids = aws_subnet.my_subnets[*].id

  tags = {
    Name = "MyDBSubnetGroup"
  }
}

resource "aws_security_group" "my_security_group" {
  name        = "mysql_sg"
  description = "Allow MySQL inbound traffic"
  vpc_id      = aws_vpc.my_vpc.id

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
    Name = "MySQLSecurityGroup"
  }
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MyVPC"
  }
}

resource "aws_subnet" "my_subnets" {
  count = 2
  vpc_id = aws_vpc.my_vpc.id
  cidr_block = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = {
    Name = "MySubnet-${count.index}"
  }
}

data "aws_availability_zones" "available" {}