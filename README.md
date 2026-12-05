# BuildProcessDemo - CEN4802 Final Project

## Project Overview

BuildProcessDemo is a Java web application developed for CEN4802 - Software Integration, Configuration, and Testing.

The application uses Java's built-in HTTP server to provide basic web functionality, including personalized greetings and server status information.

The purpose of this final project is to demonstrate an integrated DevOps workflow involving software development, automated testing, continuous integration, containerization, deployment, logging, monitoring, profiling, and Infrastructure as Code.

The final implementation extends previous coursework by integrating automated staging deployment, HTTP smoke testing, and Grafana k6 performance testing into the Jenkins pipeline.

## Technologies Used

- Java 17 - Application runtime
- JDK 21 - Development and Jenkins build environment
- Eclipse IDE - Application development
- Git and GitHub - Version control
- Apache Maven - Build automation
- JUnit - Unit testing
- Jenkins - Continuous integration and deployment automation
- Docker Desktop - Containerization and deployment
- Kubernetes - Container orchestration
- Terraform - Infrastructure as Code
- Grafana k6 - Automated performance testing
- VisualVM - Software profiling
- java.util.logging - Application logging
- PowerShell - Testing and troubleshooting

## Application Functionality

BuildProcessDemo provides several HTTP endpoints.

- `/` - Displays the application homepage.
- `/status` - Displays the server status.
- `/greet?name=DevOps` - Displays a personalized greeting.
- `/unknown` - Returns HTTP 404 for an unsupported endpoint.
- `/simulate-error` - Demonstrates HTTP 500 error handling.

The application runs locally on port 8081.

Local application URL:

http://localhost:8081/greet?name=DevOps

The Terraform-deployed application uses port 8095.

Deployed application URL:

http://localhost:8095/greet?name=DevOps

## Integrated DevOps Workflow

The final project demonstrates how multiple DevOps tools work together to support the software development lifecycle.

The workflow consists of the following stages:

1. Source code is maintained in GitHub.
2. Jenkins retrieves the application source code.
3. Maven compiles the application and executes JUnit tests.
4. Maven packages the application into a JAR file.
5. Docker creates a container image using the packaged application.
6. Terraform validates and provisions the deployment infrastructure.
7. Jenkins deploys the application using Terraform.
8. An automated PowerShell smoke test verifies the deployment.
9. Grafana k6 executes automated performance testing.
10. Jenkins reports the results and archives the generated JAR after a successful build.

Application logging, Docker monitoring, and VisualVM profiling provide additional information about runtime behavior and performance.

## Version Control

Git and GitHub are used to manage application source code and configuration files.

Repository: https://github.com/CGadDev/BuildProcessDemo

Final project branch: `final-project-devops`

The final project was developed in a separate branch to preserve the previous implementations.

Git provides a history of application changes, allowing earlier versions to be reviewed and restored when necessary.

## Build Automation

Apache Maven is used to compile, test, and package the application.

The primary build command is:

    mvn clean package

Maven can also be executed through Eclipse using Run As > Maven build.

The Maven build produces the application JAR file in the target directory.

Using Maven ensures that the application follows a consistent build process.

## Unit Testing

JUnit is used to verify application functionality through automated tests.

The existing test suite includes eight tests.

Verified results:

- Tests executed: 8
- Failures: 0
- Errors: 0
- Skipped: 0
- Build result: SUCCESS

Jenkins automatically executes the tests during the build stage.

If the Maven build or tests fail, the pipeline does not continue to the deployment stages.

## Continuous Integration

Jenkins automates the application build, testing, containerization, deployment, and performance validation processes.

The pipeline configuration is stored in the Jenkinsfile.

Final Jenkins job: `BuildProcessDemo-Final`

The pipeline contains seven stages:

1. Checkout Source
2. Build, Test, and Package
3. Build Docker Image
4. Terraform Validate and Plan
5. Deploy Staging
6. Smoke Test
7. Automated Performance Test

Jenkins retrieves the source code from GitHub and executes the stages in sequence.

The pipeline also publishes JUnit results and archives the packaged JAR after a successful build.

Jenkins build #5 completed successfully on December 5, 2026.

This demonstrates that the integrated workflow can build, deploy, and validate the application automatically.

## Application Containerization

Docker is used to package BuildProcessDemo into a container image.

The Dockerfile uses the Eclipse Temurin Java 17 runtime.

The Docker image contains the application JAR and starts the Java web server using:

    java -jar /app/app.jar

The application listens on internal port 8081.

Jenkins builds Docker images using a unique tag based on the Jenkins build number.

For example:

    buildprocessdemo:final-5

The existing images can be viewed using:

    docker images buildprocessdemo

Containerization provides a consistent application runtime and simplifies deployment.

## Infrastructure as Code

Terraform is used to manage the application's Docker infrastructure through declarative configuration.

The configuration is stored in:

`terraform/main.tf`

Terraform uses the Kreuzwerker Docker provider to communicate with Docker Desktop on Windows.

The configuration manages two resources:

- A Docker network named `build-demo-iac-network`.
- A Docker container named `build-demo-iac`.

The deployed container uses the following settings:

- Internal port: 8081
- External port: 8095
- Memory limit: 768 MiB
- Host address: 127.0.0.1

Terraform initialization:

    terraform -chdir=terraform init

Terraform validation:

    terraform -chdir=terraform validate

Terraform planning example:

    terraform -chdir=terraform plan -var="image_name=buildprocessdemo:final-5"

The image referenced in the plan must already exist in Docker.

The final Terraform configuration accepts the Docker image name as a variable.

This allows Jenkins to automatically deploy the image generated during the current build.

During initial verification, Terraform successfully generated a plan containing two resources to create.

Terraform state is maintained in the Jenkins workspace during automated deployments. The workspace must be preserved between builds to maintain consistent infrastructure management.

## Advanced Enhancement 1 - Automated Staging Deployment

The first advanced enhancement integrates Terraform deployment directly into Jenkins.

Previously, application builds and infrastructure management were demonstrated separately.

The final project connects these processes into a single pipeline.

After the Java application passes its unit tests, Jenkins builds the Docker image.

Jenkins then passes the generated image name to Terraform.

Terraform provisions or updates the staging container and network using the provided configuration.

This reduces manual deployment steps and improves consistency between builds.

## Advanced Enhancement 2 - Automated Smoke Testing

The project includes an automated PowerShell smoke test.

Script location:

`scripts/smoke-test.ps1`

The smoke test verifies the application after deployment.

It sends an HTTP request to:

http://127.0.0.1:8095/greet?name=DevOps

The test verifies:

- The application responds successfully.
- The HTTP status code is 200.
- The response contains the expected greeting.

The script includes retries to allow the application time to start.

If the application does not respond correctly, the test fails and Jenkins stops the pipeline.

This prevents a deployment from being considered successful based only on container creation.

## Advanced Enhancement 3 - Automated Performance Testing

Grafana k6 is used to evaluate application performance under simulated HTTP traffic.

Script location:

`scripts/load-test.js`

The performance test gradually increases the number of virtual users.

The configured stages are:

1. Increase to 5 virtual users over 5 seconds.
2. Increase to 20 virtual users over 15 seconds.
3. Decrease to 0 virtual users over 5 seconds.

The performance test evaluates the following thresholds:

- HTTP request failure rate below 1%.
- 95th percentile response time below 500 milliseconds.
- Successful response checks above 99%.

Each request verifies that the application returns HTTP status 200 and contains the expected greeting.

If a performance threshold fails, k6 returns an error code that causes the Jenkins stage to fail.

This provides an automated performance quality gate.

### Performance Testing Results

Testing against the Terraform-deployed application produced:

- HTTP requests: 819
- Successful checks: 1,638
- Failed requests: 0%
- 95th percentile response time: 2.72 milliseconds

Additional testing against the locally running Java application produced:

- HTTP requests: 825
- Successful checks: 1,650
- Failed requests: 0%
- 95th percentile response time: 1.03 milliseconds

All configured performance thresholds passed.

These results demonstrate successful application performance under the tested workload.

### Running the Performance Test

To test the deployed application:

    k6 run .\scripts\load-test.js

To test the application running locally through Eclipse:

    $env:TARGET_URL = "http://127.0.0.1:8081"
    k6 run .\scripts\load-test.js
    Remove-Item Env:\TARGET_URL

The TARGET_URL environment variable allows the same testing script to target different application environments.

## Application Logging

BuildProcessDemo uses Java's built-in java.util.logging framework.

Logging is integrated into the HTTP request handling process.

The application supports four logging levels:

- INFO - Records successful requests and application startup.
- WARNING - Records unsupported endpoints and invalid parameters.
- SEVERE - Records processing failures and exceptions.
- FINE - Records additional diagnostic information.

The logging configuration is stored in:

`src/main/resources/logging.properties`

Application logs are written to the console and log files.

The file handler supports log rotation with a maximum file size of approximately 1 MB and three retained generations.

Logs inside the deployed Docker container are stored in:

`/app/logs`

To view recent console logs:

    docker logs --tail 40 build-demo-iac

To inspect log files inside the container:

    docker exec build-demo-iac sh -c "ls -lh /app/logs"

During final project verification, the deployed container contained an active application log file of approximately 139 KB.

The logs showed successful HTTP GET requests generated during performance testing.

File logging and console logging provide useful information for troubleshooting application behavior.

## Systems Monitoring

Docker Stats and Docker Top are used to inspect application resource usage.

To monitor container resources:

    docker stats build-demo-iac

To capture a single resource snapshot:

    docker stats --no-stream build-demo-iac

During one monitoring snapshot, the deployed application reported:

- CPU usage: 0.07%
- Memory usage: 73.44 MiB
- Memory limit: 768 MiB
- Memory utilization: 9.56%
- Process count: 16

These values represent a point-in-time measurement after testing.

Docker Stats can also display resource usage continuously while k6 generates HTTP traffic.

To view running container processes:

    docker top build-demo-iac

This command confirmed that the container was executing the Java application using:

    java -jar /app/app.jar

Systems monitoring helps identify resource consumption and provides information for troubleshooting.

## Software Profiling

VisualVM is used to examine CPU activity, memory consumption, loaded classes, and thread behavior.

The application was launched locally through Eclipse and attached to VisualVM.

The Java process was identified as:

`com.christina.builddemo.BuildServer`

### Baseline Monitoring

Initial VisualVM observations included:

- CPU usage: Approximately 0.2%
- Used heap memory: Approximately 21 MB
- Live threads: 16
- Loaded classes: 3,068

These measurements provided a baseline for observing application behavior.

### Monitoring Under Load

Grafana k6 was used to generate HTTP traffic against the locally running application on port 8081.

VisualVM was used to monitor changes in JVM activity.

A later screenshot showed approximately:

- Used heap memory: 82 MB
- Live threads: 15
- Loaded classes: 3,083

The increase in used heap memory demonstrated changes in application memory consumption.

This observation alone does not indicate a memory leak because Java manages heap memory through garbage collection.

### Memory Sampling

VisualVM's Memory Sampler was used to inspect live Java objects.

The heap histogram displayed object types including:

- jdk.internal.vm.FillerElement[]
- byte[]
- java.lang.String
- java.lang.Class
- java.lang.Object[]

The memory sampler provided additional information about the distribution of live objects in memory.

Software profiling helps developers understand application behavior and investigate possible performance bottlenecks.

## Kubernetes Deployment

Kubernetes was implemented during an earlier CEN4802 assignment.

The repository contains Kubernetes deployment and service configuration files in the `k8s` directory.

The earlier implementation demonstrated deploying the application using Docker Desktop Kubernetes.

Kubernetes provides container orchestration capabilities, including replica management and service networking.

The final automated staging deployment primarily uses Terraform and Docker rather than Kubernetes.

The Kubernetes implementation remains part of the overall coursework and demonstrates an additional deployment approach.

## Project Files

Important files include:

- `BuildServer.java` - Main Java application.
- `BuildServerTest.java` - Automated JUnit tests.
- `pom.xml` - Maven configuration.
- `logging.properties` - Application logging configuration.
- `Dockerfile` - Container configuration.
- `Jenkinsfile` - Integrated DevOps pipeline.
- `terraform/main.tf` - Terraform infrastructure configuration.
- `terraform/.terraform.lock.hcl` - Terraform provider version information.
- `scripts/smoke-test.ps1` - Automated HTTP smoke testing.
- `scripts/load-test.js` - Automated performance testing.
- `k8s/` - Kubernetes deployment configurations.
- `.gitignore` - Excludes generated files and temporary data.

## Reproducing the Project

The following tools are required:

- Java JDK
- Apache Maven or Eclipse with Maven integration
- Git
- Jenkins
- Docker Desktop
- Terraform
- Grafana k6
- PowerShell

VisualVM is required for the software profiling demonstration.

The Jenkinsfile includes workstation-specific paths for Docker, Terraform, and k6. These paths must be updated when using another computer.

The Jenkins installation must also have access to Docker Desktop and the required command-line tools.

### Step 1 - Clone the Repository

    git clone https://github.com/CGadDev/BuildProcessDemo.git

    cd BuildProcessDemo

    git switch --track origin/final-project-devops

### Step 2 - Build the Application

    mvn clean package

Alternatively, use Eclipse's Maven build option.

### Step 3 - Configure Jenkins

Create a Jenkins Pipeline job.

Use the following repository:

https://github.com/CGadDev/BuildProcessDemo.git

Branch:

`*/final-project-devops`

Script path:

`Jenkinsfile`

Ensure that Jenkins has JDK and Maven tool installations configured using the names referenced by the Jenkinsfile.

### Step 4 - Run the Jenkins Pipeline

Open the Jenkins job and select Build Now.

Jenkins will automatically execute the integrated build, testing, deployment, and performance validation stages.

### Step 5 - Verify Deployment

Open:

http://localhost:8095/greet?name=DevOps

Verify the running container:

    docker ps --filter "name=build-demo-iac"

### Step 6 - Inspect Logs and Monitoring

View application logs:

    docker logs --tail 40 build-demo-iac

View container resource usage:

    docker stats build-demo-iac

View running processes:

    docker top build-demo-iac

### Step 7 - Profile the Application

Run the Java application locally through Eclipse.

Open VisualVM and select the BuildServer process.

Use the Monitor and Sampler tabs to inspect JVM activity.

Generate additional HTTP traffic using Grafana k6 to observe application behavior.

## Troubleshooting and Lessons Learned

Several issues were encountered during development.

### Jenkins Terraform PATH

Terraform initially worked through PowerShell but was not recognized by Jenkins.

The issue occurred because Jenkins did not have the same executable search path as the user's PowerShell environment.

The Jenkinsfile was updated to make Terraform available using the withEnv() Pipeline step.

After this correction, Jenkins successfully executed the Terraform stages.

### Jenkins Pipeline Syntax

An initial environment configuration caused a Groovy compilation error.

The configuration was corrected by using the supported withEnv() syntax.

The corrected pipeline subsequently completed successfully.

### Docker Image Integration

The original Terraform configuration referenced a manually created Docker image.

The final implementation introduced an image_name variable.

This allows Jenkins to deploy the Docker image generated during the current build instead of relying on a manually specified image.

### Terraform Port Conflict

During the earlier Infrastructure as Code assignment, a container deployment failed because port 8091 was occupied by another process.

The conflict was investigated using PowerShell.

The configuration was updated to use port 8095, allowing the container to deploy successfully.

This demonstrated that successful configuration validation does not guarantee that deployment will succeed in every environment.

### Performance Testing

Grafana k6 was used to generate HTTP traffic and evaluate response times.

The application passed the configured thresholds during local testing.

Integrating k6 into Jenkins allows performance failures to be reported automatically during the pipeline.

## Final Project Summary

The completed BuildProcessDemo project demonstrates all ten required DevOps concepts:

1. Version control using Git and GitHub.
2. Build automation using Maven.
3. Unit testing using JUnit.
4. Continuous integration using Jenkins.
5. Application containerization using Docker.
6. Application deployment using Terraform and Docker.
7. Application logging using java.util.logging.
8. Systems monitoring using Docker Stats and Docker Top.
9. Software profiling using VisualVM.
10. Infrastructure as Code using Terraform.

The advanced enhancements include automated staging deployment, HTTP smoke testing, and performance validation using Grafana k6.

The project demonstrates how previously separate development, testing, deployment, and operational tools can be combined into a cohesive workflow.

## Conclusion

The BuildProcessDemo final project allowed me to integrate the concepts studied throughout CEN4802 into a complete DevOps workflow.

The most significant improvement was extending the existing Jenkins pipeline to include automated infrastructure deployment and performance validation.

Terraform reduced the need for manual deployment configuration, while automated smoke testing and Grafana k6 provided additional verification that the deployed application worked correctly.

Application logging, Docker monitoring, and VisualVM profiling provided insight into the application's runtime behavior.

Overall, this project demonstrated the importance of automation, integration, troubleshooting, and operational visibility throughout the software development lifecycle.

## Acknowledgments

BuildProcessDemo was originally developed and expanded through previous CEN4802 assignments.

Existing work involving Maven, JUnit, Jenkins, Docker, Kubernetes, logging, and Terraform was reused and extended for the final project.

Previous experience with Grafana k6 from CEN4025 informed the performance-testing implementation.