
# Security group for the Jenkins automation server.
resource "aws_security_group" "jenkins" {
  name        = "automated-cicd-jenkins-sg"
  description = "Security group for Jenkins server"
  vpc_id      = aws_vpc.main.id

  # Allow SSH access only from your public IP.
  ingress {
    description = "SSH access from administrator IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["223.185.129.108/32"]
  }

  # Allow GitHub webhook requests to reach Jenkins.
  ingress {
    description = "Jenkins web and webhook access"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound communication for Jenkins operations.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "automated-cicd-jenkins-sg"
  }
}

# Security group for the application deployment server.
resource "aws_security_group" "application" {
  name        = "automated-cicd-application-sg"
  description = "Security group for application server"
  vpc_id      = aws_vpc.main.id

  # Allow SSH connections only from the Jenkins server.
  ingress {
    description     = "SSH from Jenkins server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id]
  }

  # Allow Flask health checks and deployment access only from Jenkins.
  ingress {
    description     = "Flask access from Jenkins server"
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id]
  }

  # Allow outbound communication for application operations.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "automated-cicd-application-sg"
  }
}
