# Wisecow – Automated CI/CD Deployment on AWS EC2 with Kubernetes

## 1. Project Overview

Wisecow is a containerized application deployed on an AWS EC2 instance using K3s (lightweight Kubernetes). The project implements an automated CI/CD pipeline using GitHub Actions and Docker Hub.

Whenever code is pushed to the `main` branch, GitHub Actions automatically builds a Docker image, pushes it to Docker Hub, and deploys the updated image to the Kubernetes cluster running on AWS EC2.

**Live Application:** http://16.4.109.17/

## 2. Project Objectives

- Containerize the Wisecow application using Docker.
- Deploy the application on AWS EC2 using Kubernetes (K3s).
- Automate Docker image building and publishing.
- Implement CI/CD using GitHub Actions.
- Configure Kubernetes Deployment, Service, and Ingress.
- Implement deployment health checks and rollback.
- Expose the application publicly through an AWS Elastic IP.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Cloud server hosting |
| Ubuntu | Operating system |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| K3s | Kubernetes orchestration |
| Kubernetes | Deployment and service management |
| NGINX Ingress Controller | External HTTP traffic routing |
| GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| SSH | Secure remote deployment |

## 4. System Architecture

```text
          Developer
              |
              v
       GitHub Repository
              |
         Push to main
              |
              v
       GitHub Actions
              |
       Build Docker Image
              |
              v
          Docker Hub
              |
        Push Image Tags
       latest and SHA
              |
              v
        SSH Connection
              |
              v
       AWS EC2 Instance
          (Ubuntu)
              |
              v
        K3s Kubernetes
              |
       Kubernetes Deployment
              |
              v
          Wisecow Pod
              |
        Kubernetes Service
              |
              v
       NGINX Ingress
              |
              v
        Public HTTP Access
```

## 5. Docker Implementation

The application is packaged into a Docker image using a Debian-based lightweight image.

The Docker image installs the required application dependencies:

- fortune-mod
- fortunes-min
- cowsay
- netcat-openbsd
- ca-certificates

The container runs using a non-root user (`10001`) to improve security.

**Docker image:**

```text
kunalprajapat854/wisecow
```

**Image tags:**
- `latest`
- `sha-<commit-hash>`

### Build Docker Image

```bash
docker build -t wisecow:1.1 .
```

### Run Docker Container

```bash
docker run -d \
  --name wisecow \
  -p 4499:4499 \
  wisecow:1.1
```

### Test Application

```bash
curl http://localhost:4499/
```

## 6. AWS EC2 Infrastructure

The application is deployed on an Ubuntu-based AWS EC2 instance.

**Infrastructure details:**

| Component | Configuration |
|---|---|
| Cloud Provider | AWS |
| Compute Service | EC2 |
| Operating System | Ubuntu |
| Kubernetes Distribution | K3s |
| Public IP | 16.4.109.17 |
| Application Port | 4499 |
| Public Access Port | 80 |

An AWS Elastic IP is used to maintain a stable public IP address.

### Connect to EC2

```bash
ssh -i your-key.pem ubuntu@16.4.109.17
```

### Verify Kubernetes Node

```bash
sudo kubectl get nodes
```

## 7. Kubernetes Deployment

K3s is used to run the Wisecow application in a Kubernetes cluster.

The Kubernetes configuration consists of three main resources:

### A. Deployment

The Deployment manages the Wisecow application pod.

Configuration includes:

- One application replica.
- Docker Hub image.
- Container port `4499`.
- Readiness probe.
- Liveness probe.
- CPU and memory requests and limits.
- Automatic image updates through CI/CD.

### B. Service

A ClusterIP Service exposes the application internally within the Kubernetes cluster.

```text
Service Port: 80
Target Port: 4499
```

### C. Ingress

NGINX Ingress Controller routes incoming HTTP requests to the Wisecow Service.

The Ingress uses:

```text
Ingress Class: nginx
Path: /
Backend Service: wisecow-service
Backend Port: 80
```

### Apply Kubernetes Manifests

```bash
sudo kubectl apply -f wisecow-deployment.yaml
sudo kubectl apply -f wisecow-ingress.yaml
```

### Verify Deployment

```bash
sudo kubectl get pods
sudo kubectl get deployments
sudo kubectl get services
sudo kubectl get ingress
```

### Check Rollout Status

```bash
sudo kubectl rollout status deployment/wisecow
```

## 8. CI/CD Pipeline Using GitHub Actions

The project uses GitHub Actions to automate the complete build and deployment process.

Workflow file:

```text
.github/workflows/docker-build.yml
```

### Pipeline Execution Steps

**Step 1 – Source Code Checkout**

GitHub Actions checks out the latest source code from the `main` branch.

**Step 2 – Docker Buildx Setup**

Configures Docker Buildx for building container images.

**Step 3 – Docker Hub Authentication**

Authenticates with Docker Hub using GitHub repository secrets.

**Step 4 – Generate Image Tags**

Generates two image tags:

- `latest`
- `sha-<commit-hash>`

**Step 5 – Build and Push Docker Image**

Builds the Docker image and pushes it to Docker Hub.

**Step 6 – Configure SSH**

Configures secure SSH access to the AWS EC2 instance using GitHub secrets and a verified host key.

**Step 7 – Deploy to Kubernetes**

Connects to EC2 and updates the Kubernetes Deployment with the newly published SHA-tagged image.

**Step 8 – Rollback Mechanism**

If the Kubernetes rollout fails, the workflow attempts to restore the previous Deployment revision.

**Step 9 – Cleanup**

Removes the temporary SSH private key from the GitHub Actions runner.

### CI/CD Workflow

```text
Code Push
   |
   v
GitHub Actions Trigger
   |
   v
Checkout Source Code
   |
   v
Build Docker Image
   |
   v
Push Image to Docker Hub
   |
   v
Configure Secure SSH
   |
   v
Connect to AWS EC2
   |
   v
Update Kubernetes Image
   |
   v
Check Deployment Rollout
   |
   +---- Success ---> Deployment Complete
   |
   +---- Failure ---> Rollback Previous Version
```

## 9. GitHub Repository Secrets

The following secrets are configured in GitHub Actions:

| Secret Name | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub access token |
| `EC2_HOST` | AWS EC2 Elastic IP |
| `EC2_USER` | EC2 SSH username |
| `EC2_SSH_PRIVATE_KEY` | Private SSH key for EC2 |
| `EC2_KNOWN_HOSTS` | Verified SSH host key entry |

**Security Note:** Credentials and private keys are stored as GitHub Actions secrets and are not committed to the repository.

## 10. Application Testing and Verification

The following commands are used to verify the deployment.

### Check Application HTTP Response

```bash
curl -I http://16.4.109.17/
```

Expected response:

```text
HTTP/1.1 200
```

### Check Kubernetes Pods

```bash
sudo kubectl get pods
```

Expected status:

```text
READY   STATUS
1/1     Running
```

### Check Deployment

```bash
sudo kubectl rollout status deployment/wisecow
```

Expected output:

```text
deployment "wisecow" successfully rolled out
```

### Check Application Logs

```bash
sudo kubectl logs deployment/wisecow
```

## 11. Security and Reliability

The following practices are implemented:

- SSH key-based authentication for remote deployment.
- SSH host key verification using `StrictHostKeyChecking=yes`.
- GitHub Actions secrets for sensitive credentials.
- Non-root Docker container execution.
- Kubernetes readiness and liveness probes.
- CPU and memory resource requests and limits.
- Version-specific Docker image tags using Git commit SHA.
- Kubernetes rollout monitoring and rollback attempt.

## 12. Challenges and Solutions

| Challenge | Solution |
|---|---|
| Missing fortune database | Installed `fortunes-min` inside the Docker image. |
| Container networking | Configured the application port and Kubernetes Service correctly. |
| Public application access | Configured NGINX Ingress and AWS security group access. |
| Kubernetes image updates | Used Docker Hub image tags and `kubectl set image`. |
| SSH host key verification failure | Updated the known_hosts entry for the new Elastic IP. |
| Failed deployment handling | Implemented Kubernetes rollout monitoring and rollback. |

## 13. Project Outcome

The Wisecow application is successfully deployed on AWS EC2 using K3s.

The CI/CD pipeline automatically builds and publishes Docker images and updates the Kubernetes Deployment when changes are pushed to the `main` branch.

The application is accessible through the AWS Elastic IP over HTTP.

**Deployment URL:** http://16.4.109.17/

## 14. Future Improvements

- Configure HTTPS using a suitable domain or supported IP certificate workflow.
- Automate SSL certificate renewal.
- Add monitoring using Prometheus and Grafana.
- Add centralized logging.
- Implement automated security and vulnerability scanning.
- Configure infrastructure provisioning using Terraform.

## 15. Repository Structure

```text
wisecow/
│
├── .github/
│   └── workflows/
│       └── docker-build.yml
│
├── Dockerfile
├── wisecow.sh
├── wisecow-deployment.yaml
├── wisecow-ingress.yaml
├── .gitignore
└── README.md
```

## 16. Conclusion

This project demonstrates practical implementation of containerization, Kubernetes orchestration, cloud infrastructure, and CI/CD automation.

It provides hands-on experience with Docker, AWS EC2, K3s, NGINX Ingress, Docker Hub, GitHub Actions, SSH authentication, and deployment rollback.

The solution establishes an automated deployment workflow that reduces manual deployment effort and improves deployment consistency.

---

**Project:** Wisecow – CI/CD Deployment on AWS EC2 using Kubernetes

**Docker Hub:** `kunalprajapat854/wisecow`

**Application:** http://16.4.109.17/
