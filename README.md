# CloudDeploy --- Automated CI/CD Pipeline on AWS

An end-to-end DevOps project that automatically tests, containerizes,
and deploys a Python Flask application to AWS EC2 whenever code is
pushed to GitHub.

The project uses **GitHub Webhooks, Jenkins, Pytest, Docker, SSH/SCP,
Terraform, and AWS**. A GitHub push to `main` triggers Jenkins
immediately; no Poll SCM or periodic polling is used.

**Repository:** https://github.com/jyotics24/automated-cicd-project\
**Application:** CloudDeploy DevOps Dashboard\
**AWS Region:** Asia Pacific (Mumbai), `ap-south-1`

------------------------------------------------------------------------

## Project status

The infrastructure has been provisioned with Terraform and the first
end-to-end Jenkins deployment completed successfully.

-   Jenkins build **#1** was started by a GitHub push webhook.
-   Source checkout and Python dependency installation succeeded.
-   **2 Pytest tests passed.**
-   Docker image `automated-cicd-app:1` built successfully.
-   The image was transferred to the application EC2 instance using SCP.
-   The application container started successfully.
-   Jenkins called `/health` and received HTTP 200 with
    `{"status":"healthy", ...}`.
-   The running container was independently verified using AWS Systems
    Manager Run Command.

The current test deployment endpoints are listed below. Public IP
addresses can change if instances are replaced or their public IPs
change.

  ------------------------------------------------------------------------------------------
  Service                             Current address
  ----------------------------------- ------------------------------------------------------
  CloudDeploy application             http://65.2.29.196:5000/

  Application health endpoint         http://65.2.29.196:5000/health

  Jenkins                             http://3.110.86.68:8080/

  Jenkins pipeline job                http://3.110.86.68:8080/job/automated-cicd-pipeline/
  ------------------------------------------------------------------------------------------

**Testing access note:** Port `5000` on the application security group
was temporarily opened to `0.0.0.0/0` in the AWS Console to test public
browser access. That temporary manual rule is not represented in the
Terraform security-group configuration. Remove it after testing, or
deliberately codify an approved access design in Terraform before
relying on it. The Flask development server is for this demonstration
and is not a production WSGI deployment.

------------------------------------------------------------------------

## Project overview

The project demonstrates a push-triggered CI/CD process:

1.  A developer changes application code and pushes to GitHub `main`.
2.  GitHub sends a push webhook to Jenkins.
3.  Jenkins checks out the latest repository revision and reads
    `Jenkinsfile`.
4.  Jenkins creates a Python virtual environment and installs
    `requirements.txt`.
5.  Pytest runs the application tests.
6.  Jenkins builds a Docker image tagged with the Jenkins build number
    and `latest`.
7.  Jenkins exports and compresses the image, then transfers it to the
    application EC2 instance using SCP.
8.  Jenkins connects to the application instance over SSH, loads the
    image, removes the previous container, and starts the updated
    container.
9.  Jenkins calls the application's `/health` endpoint and reports
    success when it receives a healthy response.

A failed test stops the pipeline before the deployment stages.

## Architecture

``` text
Developer
   |
   | git push origin main
   v
GitHub repository (main)
   |
   | Push webhook
   v
Jenkins EC2
   |
   | Checkout repository / Jenkinsfile
   | Create Python virtual environment
   | Install requirements
   | Run Pytest
   | Build Docker image
   | docker save + gzip
   | SCP image over private network
   v
Application EC2
   |
   | docker load
   | replace application container
   | docker run -d
   v
CloudDeploy Flask application
   |
   | GET /health
   v
Jenkins health-check result
```

### AWS network layout

The Terraform configuration creates a VPC and subnet, internet gateway
and route table, security groups, IAM roles/instance profiles, and two
EC2 instances:

-   **Jenkins EC2:** hosts Jenkins and runs the pipeline.
-   **Application EC2:** receives and runs the Dockerized Flask
    application.

The application server's private address used by the current Jenkinsfile
is `10.0.1.120`. Jenkins connects to it over the VPC network. SSH key
material for application deployment is stored in Jenkins Credentials,
not in the repository.

------------------------------------------------------------------------

## Complete CI/CD workflow

  -----------------------------------------------------------------------
  Stage                   What happens            Main tools
  ----------------------- ----------------------- -----------------------
  1\. Source control      Commit and push         Git, GitHub
                          application changes to  
                          `main`                  

  2\. Trigger             GitHub push event       GitHub Webhook
                          notifies Jenkins        

  3\. Checkout            Jenkins retrieves the   Jenkins, Git
                          latest source revision  

  4\. Dependencies        Creates `.venv` and     Python, pip
                          installs                
                          `requirements.txt`      

  5\. Tests               Runs homepage and       Pytest
                          health endpoint tests   

  6\. Image build         Builds and tags the     Docker, Dockerfile
                          application container   
                          image                   

  7\. Image transfer      Exports, compresses,    Docker, gzip, SCP, SSH
                          and copies image to app 
                          EC2                     

  8\. Deployment          Loads image and         Docker, SSH
                          replaces the running    
                          container               

  9\. Verification        Calls `/health` and     curl, Flask
                          checks for a successful 
                          response                
  -----------------------------------------------------------------------

The Jenkins job uses **GitHub hook trigger for GITScm polling**, which
is the webhook-trigger integration. The project does not use the Jenkins
**Poll SCM** schedule or **Build periodically**.

## Technology stack

  -----------------------------------------------------------------------
  Technology                          Role in this project
  ----------------------------------- -----------------------------------
  AWS EC2                             Separate Jenkins and application
                                      servers

  AWS VPC                             Isolated network for project
                                      resources

  AWS Security Groups                 Instance-level network access rules

  AWS IAM                             Instance roles and permissions

  AWS Systems Manager (SSM)           Remote command execution and
                                      instance management

  Amazon S3                           Terraform remote state storage

  Terraform                           Infrastructure as Code

  Jenkins                             CI/CD orchestration

  Git and GitHub                      Source control and repository
                                      hosting

  GitHub Webhooks                     Immediate push-event notification
                                      to Jenkins

  Python                              Application and test language

  Flask                               Web application framework

  Pytest                              Automated application tests

  Docker                              Application image and container
                                      runtime

  SSH / SCP                           Secure
                                      Jenkins-to-application-server
                                      access and image transfer

  Ubuntu Linux                        EC2 operating system
  -----------------------------------------------------------------------

## Repository structure

``` text
automated-cicd-project/
├── app/
│   ├── app.py
│   ├── static/
│   └── templates/
│       └── index.html
├── tests/
│   └── test_app.py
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
├── Dockerfile
├── Jenkinsfile
├── requirements.txt
├── README.md
└── .gitignore
```

## CloudDeploy dashboard

The Flask homepage is a project dashboard that describes the deployment
and its components. It includes:

-   Project introduction and links to the GitHub repository.
-   CI/CD workflow overview and detailed stages.
-   Technology stack used in the implementation.
-   Project operations and capabilities.
-   AWS, Docker, Jenkins, and Terraform information.
-   Live application health status using the Flask `/health` endpoint.
-   Periodic health refresh in the browser.

## Application endpoints

### Homepage

``` text
GET /
```

Displays the CloudDeploy dashboard.

### Health endpoint

``` text
GET /health
```

Returns a JSON response similar to:

``` json
{
  "status": "healthy",
  "timestamp": "UTC timestamp"
}
```

The timestamp is generated by the application. Jenkins uses this
endpoint after deployment to verify that the new container responds.

------------------------------------------------------------------------

## Running locally

### 1. Clone the repository

``` bash
git clone https://github.com/jyotics24/automated-cicd-project.git
cd automated-cicd-project
```

### 2. Create and activate a virtual environment

On Linux or Git Bash:

``` bash
python3 -m venv .venv
source .venv/bin/activate
```

On Windows PowerShell:

``` powershell
py -m venv .venv
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

``` bash
python -m pip install -r requirements.txt
```

### 4. Run tests

``` bash
python -m pytest -v
```

The current test suite checks the homepage and health endpoint. The last
Jenkins run reported **2 passed**.

### 5. Start the Flask application

``` bash
python app/app.py
```

Open:

``` text
http://127.0.0.1:5000/
```

------------------------------------------------------------------------

## Docker usage

Build the image:

``` bash
docker build -t automated-cicd-app:local .
```

Run the container:

``` bash
docker run -d \
  --name automated-cicd-container \
  --restart unless-stopped \
  -p 5000:5000 \
  automated-cicd-app:local
```

Check the container:

``` bash
docker ps
docker logs --tail 50 automated-cicd-container
```

Test the health endpoint:

``` bash
curl http://127.0.0.1:5000/health
```

Stop and remove the local container when finished:

``` bash
docker rm -f automated-cicd-container
```

------------------------------------------------------------------------

## Terraform and AWS infrastructure

Terraform manages the project's AWS networking, security groups, IAM
roles/instance profiles, and EC2 instances. The infrastructure
configuration is under `terraform/infrastructure`.

The current S3 backend configuration uses:

  Setting         Value
  --------------- ------------------------------------
  Region          `ap-south-1`
  State key       `infrastructure/terraform.tfstate`
  State storage   Amazon S3
  State locking   Native S3 lockfile
  Encryption      Enabled

The configured bucket name is `automated-cicd-tfstate-005499952246`.

### Prerequisites

Before running Terraform, configure:

-   Terraform CLI.
-   AWS CLI.
-   An AWS account with permissions required by the Terraform
    configuration.
-   An AWS CLI profile named `cicd-terraform-user`, or update the
    commands to use your own profile.
-   The SSH public key file expected by `key_pair.tf` at
    `~/.ssh/automated-cicd-project-key.pub`.

Never commit the matching private key, AWS access keys, Terraform state,
or secret values to GitHub.

### Initialize and validate

From the repository root:

``` bash
cd terraform/infrastructure
terraform init
terraform validate
terraform plan
```

Review the complete plan before applying. Pay particular attention to
EC2 replacement, security-group ingress, IAM permissions, and estimated
AWS charges.

### Provision resources

``` bash
terraform apply
```

Confirm only after reviewing the plan and verifying the proposed
resources are correct. After provisioning, retrieve the new instance IP
addresses from Terraform outputs or the AWS Console and update the
Jenkinsfile and Jenkins/GitHub configuration as needed.

### Terraform remote state

The S3 backend is configured in `backend.tf`. Keep the remote state
bucket separate from the infrastructure resources managed by the main
configuration. Do not delete the state bucket when cleaning up EC2 and
networking resources if you intend to reuse the existing backend.

------------------------------------------------------------------------

## Jenkins and GitHub webhook setup

### Jenkins pipeline job

Create a Jenkins Pipeline job named:

``` text
automated-cicd-pipeline
```

Configure:

  -----------------------------------------------------------------------------------------------
  Setting                             Value
  ----------------------------------- -----------------------------------------------------------
  Definition                          Pipeline script from SCM

  SCM                                 Git

  Repository URL                      `https://github.com/jyotics24/automated-cicd-project.git`

  Branch specifier                    `*/main`

  Script path                         `Jenkinsfile`

  Build trigger                       GitHub hook trigger for GITScm polling
  -----------------------------------------------------------------------------------------------

Do not enable **Poll SCM** or **Build periodically**.

The Jenkins controller requires Git, Docker access for the Jenkins user,
and the SSH Agent plugin. Store the application EC2 SSH private key in
Jenkins Credentials with the credential ID expected by the Jenkinsfile
(`application-ec2-ssh`).

### GitHub webhook

In the GitHub repository, open **Settings → Webhooks → Add webhook**.

For the current Jenkins public address, the payload URL format is:

``` text
http://<JENKINS_PUBLIC_IP>:8080/github-webhook/
```

Set content type to `application/json`, select **Just the push event**,
and keep the webhook active. When Jenkins is recreated, update the URL
to its new public IP. For a long-lived deployment, use a secured HTTPS
endpoint and configure a webhook secret.

------------------------------------------------------------------------

## Push a change and deploy automatically

Make a change in the project, then stage only the intended files. For
example, after editing the dashboard:

``` bash
git status --short
git add app/templates/index.html
git commit -m "Update CloudDeploy dashboard"
git push origin main
```

GitHub sends the push event to Jenkins. Open the Jenkins pipeline job
and inspect the new build's Console Output.

A successful deployment should show:

-   GitHub push trigger.
-   Checkout of the latest `main` commit.
-   Dependency installation.
-   Passing Pytest tests.
-   Docker image build.
-   Successful image transfer.
-   Successful container deployment.
-   A passing `/health` check.
-   `Finished: SUCCESS`.

Do not use `git add .` blindly. Check `git status` first and never stage
SSH keys, `.tfstate` files, saved plan files, credentials, or local
environment files.

------------------------------------------------------------------------

## Deployment troubleshooting

### Check the application container

Use AWS Systems Manager Run Command on the application EC2 instance:

``` bash
sudo docker ps
sudo docker logs --tail 50 automated-cicd-container
```

### Check the health endpoint from the Jenkins server

``` bash
curl --fail --silent --show-error http://10.0.1.120:5000/health
```

The private IP above is the current application EC2 address and may
change after infrastructure recreation.

### Common failure points

-   **Webhook did not trigger Jenkins:** check GitHub Recent Deliveries,
    the webhook URL, Jenkins reachability, and the GitHub hook trigger
    setting.
-   **Tests failed:** inspect the Pytest output and fix the application
    or test before deployment.
-   **Docker command failed on Jenkins:** verify Docker is running and
    the Jenkins user has Docker socket permissions.
-   **SCP/SSH failed:** verify the Jenkins credential ID, SSH Agent
    plugin, app EC2 key pair, private IP, and security-group rules.
-   **Health check failed:** inspect the application container logs and
    verify the app is listening on port `5000`.

------------------------------------------------------------------------

## Security notes

-   Keep SSH private keys and AWS credentials out of source control.
-   Use IAM roles and least-privilege permissions for EC2 workloads.
-   Restrict SSH access to trusted sources.
-   Keep the application port private except when temporary public
    testing is explicitly required.
-   The current public port `5000` test rule was added manually in the
    AWS Console and is not part of Terraform. Remove it after testing or
    manage an intentionally approved rule through Terraform.
-   Jenkins is currently accessed over HTTP on port `8080`; use HTTPS
    and restrict access for a production deployment.
-   The current Flask container runs the built-in development server.
    Use a production WSGI server such as Gunicorn and
    HTTPS/reverse-proxy infrastructure before production use.
-   Review Terraform plans before applying or destroying resources.

## AWS cost management and cleanup

EC2 instances and other AWS resources can incur charges while running.
When the project is no longer needed, review the Terraform destroy plan:

``` bash
cd terraform/infrastructure
terraform plan -destroy
```

If the plan contains only the intended project resources, destroy them:

``` bash
terraform destroy
```

Check remaining billable resources in the AWS Billing console, including
snapshots, unattached volumes, public IPv4 addresses, and resources not
managed by this Terraform state. The separately retained S3 backend
bucket can continue to incur storage and request charges.

------------------------------------------------------------------------

## Future improvements

-   Replace Flask's development server with Gunicorn.
-   Add HTTPS and a custom domain.
-   Configure a secure reverse proxy or Application Load Balancer.
-   Add CloudWatch logs, alarms, and notifications.
-   Consider Amazon ECR for image storage.
-   Add deployment rollback and stronger release validation.
-   Expand automated test coverage and security scanning.
-   Secure Jenkins and GitHub webhook communication.

------------------------------------------------------------------------

## Author

**Jyotiprakash Khuntia**

-   GitHub profile: https://github.com/jyotics24
-   Project repository:
    https://github.com/jyotics24/automated-cicd-project

------------------------------------------------------------------------

Built to demonstrate practical DevOps skills in AWS, Terraform, Jenkins,
Docker, GitHub Webhooks, Python, Flask, Pytest, Linux, and automated
application deployment.
