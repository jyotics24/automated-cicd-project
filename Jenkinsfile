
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

        // Application EC2 private IP address.
        APP_SERVER = '10.0.1.204'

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
                // Build the Docker image with a unique build number.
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
                // Temporarily provide the SSH credential to this stage.
                sshagent(credentials: [SSH_CREDENTIAL]) {
                    sh '''
                        set -e

                        # Save the Docker image as a compressed archive.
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
                // Authenticate securely using the Jenkins SSH credential.
                sshagent(credentials: [SSH_CREDENTIAL]) {
                    sh '''
                        ssh -o StrictHostKeyChecking=accept-new \
                            ubuntu@${APP_SERVER} "
                                set -e

                                # Load the transferred Docker image.
                                sudo docker load -i /home/ubuntu/app-image.tar.gz

                                # Stop and remove the previous container.
                                sudo docker rm -f ${CONTAINER_NAME} || true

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
                // Verify the Flask health endpoint inside the deployed container.
                sshagent(credentials: [SSH_CREDENTIAL]) {
                    sh '''
                        ssh -o StrictHostKeyChecking=accept-new \
                            ubuntu@${APP_SERVER} "
                                set -e

                                # Retry the health check if the application needs startup time.
                                for attempt in 1 2 3 4 5 6; do
                                    if sudo docker exec ${CONTAINER_NAME} python -c 'import urllib.request; r = urllib.request.urlopen(\"http://127.0.0.1:5000/health\", timeout=5); print(r.read().decode()); assert r.status == 200'; then
                                        echo 'Application health check passed.'
                                        exit 0
                                    fi

                                    sleep 5
                                done

                                echo 'Application health check failed.'
                                exit 1
                            "
                    '''
                }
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
            // Clean up the temporary Docker image archive.
            sh 'rm -f app-image.tar.gz'
        }
    }
}
