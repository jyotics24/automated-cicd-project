
# 🚀 Automated CI/CD Pipeline on AWS

An end-to-end automated CI/CD project that builds, tests, containerizes, and deploys a Python Flask application to AWS EC2 using GitHub Webhooks, Jenkins, Docker, and Terraform.

The project demonstrates how a GitHub code push can automatically trigger a Jenkins pipeline and deploy an updated application to AWS EC2.

---

## 🌐 Live Application

**CloudDeploy Dashboard:**  
http://3.110.105.75:5000/

**Application Health Check:**  
http://3.110.105.75:5000/health

The application is publicly accessible over IPv4 through AWS EC2 on port 5000.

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

The deployment process is automated without requiring manual Jenkins build execution.

---

## 🏗️ Architecture

```text
Developer
    |
    | Git Push
    v
GitHub Repository
    |
    | GitHub Webhook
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
| Linux | Server administration |

---

## 📂 Project Structure

```text
automated-cicd-project/
│
├── app/
│   ├── app.py
│   └── templates/
│       └── index.html
│
├── tests/
│   └── test_app.py
│
├── terraform/
│   ├── bootstrap/
│   └── infrastructure/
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
GitHub stores the application source code.

### 2. Webhook Trigger
GitHub Webhooks automatically notify Jenkins whenever code is pushed.

### 3. Checkout
Jenkins retrieves the latest source code from the repository.

### 4. Install Dependencies
Python dependencies are installed in a virtual environment.

### 5. Automated Testing
Pytest executes application tests to verify functionality.

### 6. Docker Image Build
Jenkins builds a Docker image containing the Flask application.

### 7. Image Transfer
The Docker image is transferred to Application EC2 using SSH/SCP.

### 8. Application Deployment
Docker deploys the updated Flask application on the Application EC2 instance.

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
http://3.110.105.75:5000/
```

Displays the CloudDeploy DevOps dashboard.

### Health Check

```text
http://3.110.105.75:5000/health
```

Returns the application health status and timestamp in JSON format.

Example response:

```json
{
    "status": "healthy",
    "timestamp": "2026-12-29T12:51:50.302684+00:00"
}
```

---

## 🧪 Automated Testing

Run the application tests locally:

```bash
python -m pytest -v
```

Current test coverage:

- Homepage response and HTML content.
- Application health endpoint.

**Latest verified test result: 2 tests passed.**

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

The automated deployment was successfully verified through Jenkins Build #4.

Verified results:

- GitHub push automatically triggered Jenkins.
- Source code checkout completed.
- Python dependencies installed successfully.
- Two automated tests passed.
- Docker image built successfully.
- Image transferred to Application EC2.
- Updated Flask application deployed successfully.
- Health endpoint returned HTTP 200.
- Jenkins pipeline completed with `SUCCESS`.

---

## 🔐 Security and Access

- AWS Security Groups control inbound and outbound traffic.
- Jenkins accesses the application server through its security group.
- SSH access between the Jenkins and Application EC2 instances is configured.
- The Flask application is publicly accessible through TCP port 5000.
- Terraform remote state is stored in an S3 bucket with encryption and versioning.

---

## 🔮 Future Improvements

- Configure Amazon CloudWatch log collection.
- Configure HTTPS and a custom domain.
- Improve application monitoring.
- Further strengthen infrastructure security.

---

## 👨‍💻 Author

**Jyotiprakash Khuntia**

GitHub: https://github.com/jyotics24

Repository: https://github.com/jyotics24/automated-cicd-project

---

Built to demonstrate practical DevOps skills in AWS, Terraform, Jenkins, Docker, GitHub Webhooks, Python, Flask, and automated deployment.
