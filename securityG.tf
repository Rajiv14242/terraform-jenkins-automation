resource "aws_security_group" "sg-alb" {
  name        = "alb-sg-${var.environment}"
  description = "security group for application load balancer"
  vpc_id      = aws_vpc.my-vpc.id
  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "alb-sg-${var.environment}"
  }
}


resource "aws_security_group" "app-sg" {
  name        = "app-sg-${var.environment}"
  description = "security group for ec2 instances"
  vpc_id      = aws_vpc.my-vpc.id
  ingress {
    description     = "HTTP from Internet"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.sg-alb.id]
  }

  ingress {
    description     = "HTTPS from Internet"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.sg-alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "app-sg-${var.environment}"
  }
}

# Security Group for SSH access (optional - restrict to your IP)
resource "aws_security_group" "allow_ssh" {
  name        = "allow-ssh-${var.environment}"
  description = "Allow SSH access - RESTRICT THIS TO YOUR IP IN PRODUCTION"
  vpc_id      = aws_vpc.my-vpc.id

  ingress {
    description = "SSH from anywhere - CHANGE THIS"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # TODO: Change to your IP: ["YOUR_IP/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ssh-security-group-${var.environment}"
  }
}