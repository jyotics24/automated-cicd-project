
# Register the project's public SSH key with AWS EC2.
resource "aws_key_pair" "cicd" {
  key_name = "automated-cicd-project-key"

  # Read the public SSH key using the expanded home directory path.
  public_key = file(pathexpand("~/.ssh/automated-cicd-project-key.pub"))

  # Identify the SSH key pair in AWS.
  tags = {
    Name    = "automated-cicd-project-key"
    Project = "automated-cicd-project"
  }
}
