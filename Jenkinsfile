pipeline {
    agent any

    tools {
        jdk 'JDK-21'
        maven 'Maven-3'
    }

    options {
        skipDefaultCheckout(true)
    }

    stages {

        // Retrieve the final project branch from GitHub.
        stage('Checkout Source') {
            steps {
                script {
                    def checkoutInfo = checkout scm
                    echo "Building Git revision: ${checkoutInfo.GIT_COMMIT}"
                }
            }
        }

        // Compile, test, and package the Java application.
        stage('Build, Test, and Package') {
            steps {
                bat 'mvn -B clean package'
            }
        }

        // Build a uniquely tagged Docker image.
        stage('Build Docker Image') {
            steps {
                bat '"C:\\Users\\Owner\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" version'

                bat '"C:\\Users\\Owner\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" build -t buildprocessdemo:final-%BUILD_NUMBER% .'
            }
        }

        // Initialize and validate Terraform.
        stage('Terraform Validate and Plan') {
            steps {
                dir('terraform') {
                    withEnv([
                        'PATH+TERRAFORM=C:\\Users\\Owner\\AppData\\Local\\Microsoft\\WinGet\\Links'
                    ]) {
                        // Verify Terraform is accessible.
                        bat 'where terraform'
                        bat 'terraform version'

                        // Initialize the Terraform provider.
                        bat 'terraform init -input=false'

                        // Validate the infrastructure configuration.
                        bat 'terraform validate'

                        // Preview deployment using this build's image.
                        bat 'terraform plan -input=false -var="image_name=buildprocessdemo:final-%BUILD_NUMBER%" -out=staging.tfplan'
                    }
                }
            }
        }

        // Deploy the Docker image using Terraform.
        stage('Deploy Staging') {
            steps {
                dir('terraform') {
                    withEnv([
                        'PATH+TERRAFORM=C:\\Users\\Owner\\AppData\\Local\\Microsoft\\WinGet\\Links'
                    ]) {
                        // Apply the saved Terraform plan.
                        bat 'terraform apply -input=false staging.tfplan'

                        // Display the deployed application URL.
                        bat 'terraform output application_url'
                    }
                }
            }
        }

        // Verify the deployed application is responding.
        stage('Smoke Test') {
            steps {
                bat 'powershell -NoProfile -ExecutionPolicy Bypass -File scripts\\smoke-test.ps1'
            }
        }
    }

    post {

        // Publish JUnit results even if the pipeline fails.
        always {
            junit testResults: 'target/surefire-reports/*.xml',
                  allowEmptyResults: false
        }

        // Archive the packaged JAR after success.
        success {
            archiveArtifacts artifacts: 'target/*.jar',
                             fingerprint: true
        }
    }
}