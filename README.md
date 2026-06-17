# CI/CD Setup - Jenkins Pipeline + GitHub Actions

Two separate, production-style CI/CD implementations for the same deployment flow: Jenkins Pipeline and GitHub Actions.

Both follow the same trigger pattern: pipeline runs automatically after a Pull Request is merged into the main branch.

---

## Deployment Flow (Both Methods)

    Developer pushes code --> Opens PR --> PR reviewed --> PR merged to main
                                                                    |
                                                                    v
                                                    CI/CD Pipeline triggers automatically
                                                                    |
                        +---------------------------------------------------------------+
                        |                                                                 |
                        v                                                                 v
                  Run Tests                                                    Build Docker Image
                        |                                                                 |
                        v                                                                 v
                  Lint Check                                                      Push to ECR
                                                                                            |
                                                                                            v
                                                                                  Deploy to EKS (rolling update)
                                                                                            |
                                                                                            v
                                                                                     Health Check
                                                                                            |
                                                                                            v
                                                                                   Slack Notification

---

## Project Structure

    cicd-setup/
    |-- jenkins/
    |   |-- terraform/
    |   |   |-- main.tf              # Jenkins EC2 + Security Group + IAM Role
    |   |   |-- variables.tf
    |   |   |-- outputs.tf
    |   |-- jenkins-setup/
    |   |   |-- install.sh           # Jenkins + Docker + AWS CLI + kubectl install
    |   |-- Jenkinsfile              # Pipeline definition
    |-- github-actions/
    |   |-- .github/workflows/
    |       |-- ci.yml               # Runs on Pull Request (test + lint)
    |       |-- cd.yml               # Runs on merge to main (build, push, deploy)
    |-- README.md

---

## Method 1 - Jenkins Pipeline

### Step 1 - Provision Jenkins Server

    cd jenkins/terraform
    terraform init
    terraform apply

Note the jenkins_public_ip from output.

### Step 2 - Install Jenkins on EC2

    ssh -i your-key.pem ubuntu@<jenkins_public_ip>
    chmod +x install.sh
    ./install.sh

### Step 3 - Access Jenkins

Open: http://<jenkins_public_ip>:8080
Get initial admin password:

    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

### Step 4 - Configure Pipeline Job

1. New Item > Pipeline
2. Pipeline script from SCM > Git
3. Repository URL: your app repo
4. Script Path: jenkins/Jenkinsfile
5. Build Triggers: GitHub hook trigger for GITScm polling

### Step 5 - Setup GitHub Webhook

In your GitHub repo: Settings > Webhooks > Add webhook
Payload URL: http://<jenkins_public_ip>:8080/github-webhook/
Content type: application/json
Trigger: Just the push event

### Pipeline Stages

1. Checkout - pulls latest code from main branch
2. Run Tests - executes pytest
3. Build Docker Image - builds app image
4. Push to ECR - pushes image to AWS ECR
5. Deploy to EKS - rolling update via kubectl
6. Health Check - verifies app is responding
7. Post actions - Slack notification (success/failure)

---

## Method 2 - GitHub Actions

No infrastructure to provision - GitHub-hosted runners are used.

### Step 1 - Add Repository Secrets

In your GitHub repo: Settings > Secrets and variables > Actions

Add:
  - AWS_ACCESS_KEY_ID
  - AWS_SECRET_ACCESS_KEY

### Step 2 - Copy Workflow Files

Copy github-actions/.github/workflows/ folder to your app repo root.

### Step 3 - CI Workflow (ci.yml)

Triggers: on every Pull Request to main
Runs: pytest, flake8 lint, test Docker build (no push)

### Step 4 - CD Workflow (cd.yml)

Triggers: on push to main (i.e., after PR merge)
Runs:
  1. Configure AWS credentials
  2. Login to ECR
  3. Build and push Docker image (tagged with commit SHA)
  4. Update kubeconfig for EKS
  5. Deploy via kubectl set image (rolling update)
  6. Health check
  7. Notify on success/failure

---

## Jenkins vs GitHub Actions

| Feature        | Jenkins                          | GitHub Actions                   |
|----------------|-----------------------------------|------------------------------------|
| Infrastructure | Self-hosted (EC2 required)        | GitHub-hosted runners (free tier)  |
| Setup effort   | Higher (install, configure)       | Lower (just YAML files)            |
| Customization  | Very high (plugins, Groovy)        | Good (marketplace actions)         |
| Cost           | EC2 cost                          | Free for public repos              |
| Best for       | Complex, on-prem-style pipelines  | Cloud-native, GitHub-centric repos |

---

## Author

Anuj - DevOps and SRE Engineer
Working with AWS, Kubernetes, Terraform, and Observability stacks in production.

GitHub: https://github.com/anuj-devops-sre
