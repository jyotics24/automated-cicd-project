
# Define the trust policy allowing EC2 instances to use IAM roles.
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Create an IAM role for the Jenkins EC2 instance.
resource "aws_iam_role" "jenkins" {
  name               = "automated-cicd-jenkins-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# Create an IAM role for the application EC2 instance.
resource "aws_iam_role" "application" {
  name               = "automated-cicd-application-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# Allow Jenkins EC2 to use AWS Systems Manager for administration.
resource "aws_iam_role_policy_attachment" "jenkins_ssm" {
  role       = aws_iam_role.jenkins.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Allow application EC2 to use AWS Systems Manager for administration.
resource "aws_iam_role_policy_attachment" "application_ssm" {
  role       = aws_iam_role.application.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Create an instance profile for the Jenkins EC2 instance.
resource "aws_iam_instance_profile" "jenkins" {
  name = "automated-cicd-jenkins-profile"
  role = aws_iam_role.jenkins.name
}

# Create an instance profile for the application EC2 instance.
resource "aws_iam_instance_profile" "application" {
  name = "automated-cicd-application-profile"
  role = aws_iam_role.application.name
}
