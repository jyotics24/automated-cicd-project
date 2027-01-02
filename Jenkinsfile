 
pipeline {
    agent any

    // Configure pipeline execution settings.
    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 20, unit: 'MINUTES')
    }

    environment {
        // Application Docker image name.
        IMAGE_NAME = 'automated-cicd-app'

        // Private IP address of Application EC2.
        APP_SERVER = '10.0.1.120'

        // Jenkins SSH credential ID.
        SSH_CREDENTIAL = 'application-ec2-ssh'

        // Application Docker container name.
        CONTAINER_NAME = 'automated-cicd-container'
    }

    stages {

        stage('Checkout') {
            steps {
                // Download the latest source code from GitHub.
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                // Create an isolated Python virtual environment.
                sh 'python3 -m venv .venv'

                // Upgrade pip inside the virtual environment.
                sh '.venv/bin/python -m pip install --upgrade pip'

                // Install application and testing dependencies.
                sh '.venv/bin/python -m pip install -r requirements.txt'
            }
        }

        stage('Run Tests') {
            steps {
                // Execute automated application tests.
                sh '.venv/bin/python -m pytest -v'
            }
        }

        stage('Build Docker Image') {
            steps {
                // Build Docker images using the Jenkins build number.
                sh '''
                    docker build \
                        -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                        -t ${IMAGE_NAME}:latest \
                        .
                '''
            }
        }

        stage('Transfer Docker Image') {
            steps {
                // Authenticate using the configured SSH credential.
                sshagent(credentials: [SSH_CREDENTIAL]) {
                    sh '''
                        set -e

                        # Save and compress the Docker image.
                        docker save ${IMAGE_NAME}:${BUILD_NUMBER} | gzip > app-image.tar.gz

                        # Transfer the image archive to Application EC2.
                        scp -o StrictHostKeyChecking=accept-new \
                            app-image.tar.gz \
                            ubuntu@${APP_SERVER}:/home/ubuntu/app-image.tar.gz
                    '''
                }
            }
        }

        stage('Deploy Application') {
            steps {
                // Connect to Application EC2 using SSH.
                sshagent(credentials: [SSH_CREDENTIAL]) {
                    sh '''
                        set -e

                        ssh -o StrictHostKeyChecking=accept-new \
                            ubuntu@${APP_SERVER} "
                                set -e

                                # Load the new Docker image.
                                sudo docker load -i /home/ubuntu/app-image.tar.gz

                                # Remove the previous container if it exists.
                                sudo docker rm -f ${CONTAINER_NAME} >/dev/null 2>&1 || true

                                # Start the updated application container.
                                sudo docker run -d \
                                    --name ${CONTAINER_NAME} \
                                    --restart unless-stopped \
                                    -p 5000:5000 \
                                    ${IMAGE_NAME}:${BUILD_NUMBER}

                                # Remove the transferred image archive.
                                rm -f /home/ubuntu/app-image.tar.gz
                            "
                    '''
                }
            }
        }

        stage('Health Check') {
            steps {
                // Check the Flask application through its private IP.
                sh '''
                    set -e

                    # Retry the health endpoint up to six times.
                    for attempt in 1 2 3 4 5 6; do

                        if curl --fail --silent --show-error \
                            http://${APP_SERVER}:5000/health; then

                            echo 'Application health check passed.'
                            exit 0
                        fi

                        # Wait five seconds before retrying.
                        sleep 5
                    done

                    # Fail if the application does not become healthy.
                    echo 'Application health check failed.'
                    exit 1
                '''
            }
        }
    }

    post {
        success {
            // Report successful deployment.
            echo 'SUCCESS: Application deployed and health check passed.'
        }

        failure {
            // Report pipeline failure.
            echo 'FAILURE: Check Jenkins Console Output.'
        }

        always {
            // Remove the temporary Docker image archive.
            sh 'rm -f app-image.tar.gz'
        }
    }
}
