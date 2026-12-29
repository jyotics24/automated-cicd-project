# 🚀 Automated CI/CD Pipeline on AWS

An end-to-end automated CI/CD project that builds, tests, containerizes, and deploys a Python Flask application to AWS EC2 using GitHub Webhooks, Jenkins, Docker, and Terraform.

The project demonstrates how a GitHub code push automatically triggers a Jenkins pipeline, which builds and deploys an updated application to AWS EC2 without manual Jenkins build execution.

> **Infrastructure Status:** AWS infrastructure is currently destroyed to avoid ongoing cloud costs. The GitHub repository, local project code, SSH key pair, and Terraform remote state bucket are preserved. The infrastructure can be recreated using Terraform.

---

## 🌐 Application Information

**Application:** CloudDeploy Dashboard

**Homepage:** Available after infrastructure is recreated.

**Health Check:** `/health`

The application was previously accessible through AWS EC2 on port 5000. A new public IP address will be assigned when the application infrastructure is recreated.

---

## 📌 Project Overview

This project implements an automated CI/CD workflow using AWS and DevOps tools.

Whenever a developer pushes code to the GitHub repository:

1. GitHub sends a webhook notification.
2. Jenkins automatically starts the pipeline.
3. Jenkins checks out the latest source code.
4. Python dependencies are installed.
5. Pytest executes automated tests.
6. Docker builds the application image.
7. The image is transferred to the Application EC2 instance.
8. Docker deploys the updated Flask application.
9. Jenkins verifies the application using its health endpoint.

The pipeline uses a GitHub webhook for immediate triggering rather than Poll SCM or periodic polling.

---

## 🏗️ Architecture

```text
Developer
    |
    | Git Push
    v
GitHub Repository
    |
    | GitHub Push Webhook
    v
Jenkins EC2
    |
    | 1. Checkout Source Code
    | 2. Install Dependencies
    | 3. Run Pytest
    | 4. Build Docker Image
    | 5. Transfer Docker Image
    v
Application EC2
    |
    | Docker Container
    v
Python Flask Application
    |
    | Health Check
    v
CloudDeploy Dashboard
```

Terraform provisions the AWS infrastructure, while Amazon S3 stores the remote Terraform state separately.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Jenkins and application hosting |
| AWS VPC | Network infrastructure |
| AWS IAM | Access management |
| AWS S3 | Terraform remote state |
| Terraform | Infrastructure as Code |
| Jenkins | CI/CD automation |
| GitHub | Source code management |
| GitHub Webhooks | Automatic pipeline triggering |
| Docker | Application containerization |
| Python | Application development |
| Flask | Web application framework |
| Pytest | Automated testing |
| SSH / SCP | Secure server communication and image transfer |
| Linux | Server administration |

---

## 📂 Project Structure

```text
automated-cicd-project/
│
├── app/
│   ├── app.py
│   ├── static/
│   └── templates/
│       └── index.html
│
├── tests/
│   └── test_app.py
│
├── terraform/
│   ├── bootstrap/
│   └── infrastructure/
│       ├── backend.tf
│       ├── ec2.tf
│       ├── iam.tf
│       ├── key_pair.tf
│       ├── providers.tf
│       ├── sg.tf
│       └── vpc.tf
│
├── Dockerfile
├── Jenkinsfile
├── requirements.txt
├── README.md
└── .gitignore
```

---

## ⚙️ CI/CD Pipeline Stages

### 1. Source Code Management

GitHub stores the application source code in the `main` branch.

### 2. Webhook Trigger

GitHub Webhooks notify Jenkins whenever code is pushed to the repository.

### 3. Checkout

Jenkins retrieves the latest source code from GitHub.

### 4. Install Dependencies

Python dependencies are installed from `requirements.txt`.

### 5. Automated Testing

Pytest executes application tests to verify functionality. Deployment stops if tests fail.

### 6. Docker Image Build

Jenkins builds a Docker image containing the Flask application and tags it with the Jenkins build number and `latest`.

### 7. Image Transfer

The Docker image is transferred to Application EC2 using SSH/SCP.

### 8. Application Deployment

Jenkins connects to the Application EC2 instance, loads the Docker image, replaces the previous container, and starts the updated application.

### 9. Health Check

Jenkins checks the Flask `/health` endpoint and verifies successful deployment.

---

## ☁️ AWS Infrastructure

The AWS infrastructure is provisioned and managed using Terraform.

Infrastructure components include:

- Custom AWS VPC.
- Public subnet.
- Internet Gateway.
- Route table.
- Jenkins EC2 instance.
- Application EC2 instance.
- Security groups.
- IAM roles and instance profiles.
- Amazon S3 remote Terraform state.
- Native S3 state locking.

**AWS Region:** Asia Pacific (Mumbai) – `ap-south-1`

### Terraform Remote State

Terraform uses Amazon S3 to store infrastructure state remotely.

| Configuration | Value |
|---|---|
| S3 Bucket | `automated-cicd-tfstate-005499952246` |
| Region | `ap-south-1` |
| State Key | `infrastructure/terraform.tfstate` |
| Encryption | Enabled |
| State Locking | Native S3 lockfile |

The remote state bucket is preserved independently of the infrastructure resources.

---

## 🖥️ CloudDeploy Dashboard

The Flask application provides a responsive DevOps dashboard.

Dashboard features:

- Modern dark-themed interface.
- Application availability status.
- AWS EC2 infrastructure information.
- Docker containerization information.
- Jenkins CI/CD automation information.
- Terraform infrastructure information.
- GitHub-to-AWS deployment workflow.
- Live application health checks.
- Automatic health status refresh every 30 seconds.

---

## 🔗 Application Endpoints

### Homepage

```text
http://<APPLICATION_PUBLIC_IP>:5000/
```

Displays the CloudDeploy DevOps dashboard.

### Health Check

```text
http://<APPLICATION_PUBLIC_IP>:5000/health
```

Returns the application health status and timestamp in JSON format.

Example response:

```json
{
    "status": "healthy",
    "timestamp": "<UTC_TIMESTAMP>"
}
```

Replace `<APPLICATION_PUBLIC_IP>` with the public IP address assigned to the newly created Application EC2 instance.

---

## 🧪 Automated Testing

Run the application tests locally:

```bash
python -m pytest -v
```

Current test coverage:

- Homepage response and HTML content.
- Application health endpoint.

**Previously verified test result: 2 tests passed.**

---

## 🐳 Docker

Build the Docker image locally:

```bash
docker build -t automated-cicd-app .
```

Run the Docker container:

```bash
docker run -d -p 5000:5000 --name automated-cicd-container automated-cicd-app
```

Verify the application:

```text
http://127.0.0.1:5000/
```

---

## 🚀 Deployment Verification

The pipeline was previously tested successfully.

Verified functionality included:

- GitHub push automatically triggered Jenkins.
- Source code checkout completed.
- Python dependencies installed successfully.
- Two automated tests passed.
- Docker image built successfully.
- Image transferred to Application EC2.
- Updated Flask application deployed successfully.
- Health endpoint returned HTTP 200.
- Jenkins pipeline completed with `SUCCESS`.

The infrastructure is currently destroyed, so these deployment endpoints are not currently active. The pipeline must be rebuilt and tested again after provisioning new AWS resources.

---

## 🔐 Security and Access

The project uses the following security mechanisms:

- AWS Security Groups to control network access.
- IAM roles and instance profiles for AWS resource permissions.
- SSH key-based authentication between Jenkins and Application EC2.
- Jenkins Credentials Store to securely store the deployment private key.
- SSH Agent plugin to make the SSH credential available during deployment.
- Amazon S3 remote Terraform state with encryption and native state locking.

### SSH Authentication Workflow

1. The private SSH key is stored in Jenkins Credentials.
2. The matching public key is configured in the Application EC2 user's `authorized_keys`.
3. Jenkins SSH Agent makes the credential available to SSH/SCP commands.
4. Jenkins authenticates with the Application EC2 instance.
5. SCP transfers the Docker image.
6. SSH executes the deployment commands.

**Security improvements recommended for the next deployment:**

- Restrict Jenkins access to trusted IP addresses or a VPN.
- Configure HTTPS for Jenkins.
- Configure and validate a GitHub webhook secret.
- Avoid exposing Flask's development server directly to the public internet.
- Restrict application access to required network sources.
- Keep SSH private keys and AWS credentials out of GitHub.
- Consider Amazon ECR for Docker image storage.

---

## 🔄 Rebuilding the Infrastructure

The infrastructure can be recreated using the existing Terraform configuration and GitHub repository.

### 1. Clone the repository (if needed)

```bash
git clone https://github.com/jyotics24/automated-cicd-project.git

cd automated-cicd-project
```

### 2. Verify AWS access

```bash
aws sts get-caller-identity --profile cicd-terraform-user
```

### 3. Initialize Terraform

```bash
cd terraform/infrastructure

terraform init
```

### 4. Validate the configuration

```bash
terraform validate
```

### 5. Review the infrastructure plan

```bash
terraform plan
```

Review the proposed AWS resources and estimated costs before proceeding.

### 6. Provision the infrastructure

```bash
terraform apply
```

Review the Terraform execution plan and confirm only when the proposed resources are correct.

### 7. Reconfigure Jenkins and GitHub Webhook

After Jenkins is installed:

- Recreate the Jenkins credentials.
- Recreate the `automated-cicd-pipeline` job.
- Configure Pipeline script from SCM.
- Configure the GitHub push webhook using the new Jenkins public IP.
- Enable the GitHub hook trigger.
- Do not configure Poll SCM or Build periodically.

### 8. Test the deployment

Push a new commit to GitHub:

```bash
git add .

git commit -m "Test automated deployment"

git push origin main
```

Verify the Jenkins pipeline and application health endpoint.

---

## 💰 AWS Cost Management and Cleanup

AWS infrastructure can be destroyed when the project is not in use to avoid unnecessary EC2 charges.

Generate and review the destruction plan:

```bash
terraform plan -destroy
```

If the plan contains only the intended project resources, execute:

```bash
terraform destroy
```

Verify that Terraform no longer tracks infrastructure resources:

```bash
terraform state list
```

An empty result indicates that no infrastructure resources remain in this Terraform state.

Verify that the remote S3 state bucket is preserved:

```bash
aws s3api head-bucket \
  --bucket automated-cicd-tfstate-005499952246 \
  --profile cicd-terraform-user \
  --region ap-south-1
```

**Important:** Check the AWS Billing console for separately billable resources such as snapshots, retained volumes, Elastic IP addresses, NAT gateways, and other resources outside the Terraform state.

The S3 state bucket is intentionally preserved so the infrastructure can be recreated later. It may continue to incur small storage and request charges.

---

## 🔮 Future Improvements

- Configure Amazon CloudWatch log collection.
- Configure CloudWatch alarms and notifications.
- Configure HTTPS and a custom domain.
- Improve application monitoring.
- Integrate Amazon ECR for Docker image storage.
- Strengthen infrastructure security.
- Implement more comprehensive automated testing.

---

## 👨‍💻 Author

**Jyotiprakash Khuntia**

GitHub: https://github.com/jyotics24

Repository: https://github.com/jyotics24/automated-cicd-project

---

Built to demonstrate practical DevOps skills in AWS, Terraform, Jenkins, Docker, GitHub Webhooks, Python, Flask, SSH automation, and automated deployment.