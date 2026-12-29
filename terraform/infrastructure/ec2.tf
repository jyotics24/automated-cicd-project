# Find the latest official Ubuntu 24.04 LTS AMD64 image.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Create the Jenkins server and automatically install its dependencies.
resource "aws_instance" "jenkins" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.jenkins.id]
  iam_instance_profile        = aws_iam_instance_profile.jenkins.name
  key_name                    = aws_key_pair.cicd.key_name
  associate_public_ip_address = true

  # Replace Jenkins EC2 when its bootstrap configuration changes.
  user_data_replace_on_change = true

  # Install Java 21, Git, Docker and Jenkins automatically.
  user_data = <<-EOF
        #!/bin/bash
        set -eux

        # Update Ubuntu package information.
        apt-get update -y

        # Install required Jenkins and Docker dependencies.
        DEBIAN_FRONTEND=noninteractive apt-get install -y \
        fontconfig \
        openjdk-21-jre \
        git \
        docker.io \
        curl \
        wget \
        python3-venv

        # Create the trusted key directory for Jenkins.
        install -d -m 0755 /usr/share/keyrings

        # Download the updated official Jenkins LTS signing key.
        curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
        -o /usr/share/keyrings/jenkins-keyring.asc

        # Add the official Jenkins LTS package repository.
        echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
        > /etc/apt/sources.list.d/jenkins.list

        # Update package information after adding the Jenkins repository.
        apt-get update -y

        # Install Jenkins.
        DEBIAN_FRONTEND=noninteractive apt-get install -y jenkins

        # Enable and start Docker.
        systemctl enable --now docker

        # Allow Jenkins to execute Docker commands.
        usermod -aG docker jenkins

        # Enable and start Jenkins.
        systemctl enable --now jenkins
    EOF

  # Configure encrypted storage for the Jenkins server.
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  # Identify the Jenkins EC2 instance.
  tags = {
    Name = "automated-cicd-jenkins-server"
  }
}

# Create the application server and install Docker automatically.
resource "aws_instance" "application" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.application.id]
  iam_instance_profile        = aws_iam_instance_profile.application.name
  key_name                    = aws_key_pair.cicd.key_name
  associate_public_ip_address = true

  # Install Docker on the application server.
  user_data = <<-EOF
        #!/bin/bash
        set -eux

        # Update Ubuntu package information.
        apt-get update -y

        # Install Docker.
        apt-get install -y docker.io

        # Enable and start Docker.
        systemctl enable --now docker
    EOF

  # Preserve the existing application EC2 instance.
  # Its current AMI and Docker bootstrap are already in place.
  lifecycle {
    ignore_changes = [
      ami,
      user_data
    ]
  }

  # Configure encrypted storage for the application server.
  root_block_device {
    volume_size           = 10
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  # Identify the application EC2 instance.
  tags = {
    Name = "automated-cicd-application-server"
  }
}
