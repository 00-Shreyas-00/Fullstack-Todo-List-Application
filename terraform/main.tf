terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # You can change this to your preferred region
}

# ==========================================
# 1. NETWORKING LAYER (VPC & Internet Gateway)
# ==========================================

resource "aws_vpc" "todo_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "todo-vpc" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.todo_vpc.id
  tags   = { Name = "todo-igw" }
}

# ==========================================
# 2. SUBNETS
# ==========================================

# Public Subnet for the Web App
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.todo_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags                    = { Name = "todo-public-subnet" }
}

# Private Subnet for the Database
resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.todo_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "todo-private-subnet" }
}

# ==========================================
# 3. NAT GATEWAY & EIP (For Private Subnet Internet Access)
# ==========================================

resource "aws_eip" "nat_eip" {
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id # NAT resides in public
  tags          = { Name = "todo-nat-gw" }
}

# ==========================================
# 4. ROUTE TABLES & ASSOCIATIONS
# ==========================================

# Public Route Table (Points out to IGW)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.todo_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "todo-public-rt" }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Private Route Table (Points out to NAT Gateway)
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.todo_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }
  tags = { Name = "todo-private-rt" }
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

# ==========================================
# 5. SECURITY GROUPS (Firewall Rules)
# ==========================================

# Frontend/App Security Group
resource "aws_security_group" "web_sg" {
  name        = "todo-web-sg"
  description = "Allow web traffic to app"
  vpc_id      = aws_vpc.todo_vpc.id

  # HTTP Web Application Access
  ingress {
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH Access for maintenance (Restrict this to your personal IP in production!)
  ingress {
    from_port   = 22
    to_port     = 22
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

# Database Security Group (Only accepts requests originating from Web Security Group)
resource "aws_security_group" "db_sg" {
  name        = "todo-db-sg"
  description = "Allow database traffic from web app"
  vpc_id      = aws_vpc.todo_vpc.id

  ingress {
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id] # Strict source binding
  }
  
  # SSH Access from WebApp to Private Instance
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id] # Only allows SSH from the web app server
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 6. COMPUTE LAYER (EC2 Instances)
# ==========================================

# Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
  owners = ["137112412989"] # AWS standard owner account
}

# EC2 Web App Server
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # Optional initialization script to auto-install Docker on boot
  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install docker -y
              systemctl start docker
              systemctl enable docker
              EOF

  tags = { Name = "todo-express-app" }
}

# EC2 Database Server
resource "aws_instance" "db_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_subnet.id
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install docker -y
              systemctl start docker
              systemctl enable docker
	      docker run -d --name database_host -p 27017:27017 --restart always mongo:latest
              EOF

  tags = { Name = "todo-mongodb" }
}
