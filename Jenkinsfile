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

        // Retrieve application source code from GitHub.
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

        // Build a versioned Docker image.
        stage('Build Docker Image') {
            steps {
                bat '"C:\\Users\\Owner\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" version'

                bat '"C:\\Users\\Owner\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" build -t buildprocessdemo:final-%BUILD_NUMBER% .'
            }
        }

        // Initialize Terraform and preview deployment.
        stage('Terraform Validate and Plan') {
            steps {
                dir('terraform') {
                    withEnv([
                        'PATH+TERRAFORM=C:\\Users\\Owner\\AppData\\Local\\Microsoft\\WinGet\\Links'
                    ]) {
                        bat 'where terraform'
                        bat 'terraform version'

                        bat 'terraform init -input=false -plugin-dir="C:/Users/Owner/terraform-provider-mirror"'
                        bat 'terraform validate'

                        bat 'terraform plan -input=false -var="image_name=buildprocessdemo:final-%BUILD_NUMBER%" -out=staging.tfplan'
                    }
                }
            }
        }

        // Deploy the newly generated Docker image.
        stage('Deploy Staging') {
            steps {
                dir('terraform') {
                    withEnv([
                        'PATH+TERRAFORM=C:\\Users\\Owner\\AppData\\Local\\Microsoft\\WinGet\\Links'
                    ]) {
                        bat 'terraform apply -input=false staging.tfplan'
                        bat 'terraform output application_url'
                    }
                }
            }
        }

        // Verify that the application responds correctly.
        stage('Smoke Test') {
            steps {
                bat 'powershell -NoProfile -ExecutionPolicy Bypass -File scripts\\smoke-test.ps1'
            }
        }

        // Advanced enhancement:
        // Automatically verify deployment performance.
        stage('Automated Performance Test') {
            steps {
                echo 'Starting Grafana k6 performance testing...'

                // Run load test and evaluate configured thresholds.
                bat '"C:\\Program Files\\k6\\k6.exe" run scripts\\load-test.js'

                echo 'Performance testing completed successfully.'
            }
        }
    }

    post {

        // Publish unit test results.
        always {
            junit testResults: 'target/surefire-reports/*.xml',
                  allowEmptyResults: false
        }

        // Archive the JAR when the pipeline succeeds.
        success {
            archiveArtifacts artifacts: 'target/*.jar',
                             fingerprint: true

            echo 'All DevOps pipeline stages completed successfully.'
        }

        // Report pipeline failure.
        failure {
            echo 'Pipeline failed. Review the console output for details.'
        }
    }
}