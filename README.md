# Automated Secure Software Delivery Pipeline using DevSecOps Toolchain on Azure

## Overview

An end-to-end DevSecOps pipeline implementing shift-left security practices, infrastructure-as-code, and automated secure software delivery on Microsoft Azure. The project provisions cloud infrastructure using Terraform, automates server configuration using Ansible, and runs a fully automated CI/CD pipeline on GitLab with integrated security scanning at every stage.

---

## Architecture

```
Developer (Kali Linux)
        |
        v
GitLab Repository
        |
        v
GitLab CI/CD Pipeline
        |
        |---> Stage 1: Build   --> Docker Image
        |---> Stage 2: Test    --> Flask App Validation
        |---> Stage 3: Security --> Semgrep + Trivy + Gitleaks + OWASP
        |---> Stage 4: Deploy  --> Azure VM (Ubuntu 22.04)
                                        |
                                        v
                               App Live at port 5000
```

---

## Tools and Technologies

| Category | Tool | Purpose |
|---|---|---|
| Cloud | Microsoft Azure | Cloud infrastructure hosting |
| IaC | Terraform | Infrastructure provisioning as code |
| Configuration Management | Ansible | Automated server configuration |
| CI/CD | GitLab CI/CD | Pipeline automation and orchestration |
| Containerization | Docker | Application containerization |
| SAST | Semgrep | Static application security testing |
| Container Scanning | Trivy | Container image vulnerability scanning |
| SCA | OWASP Dependency Check | Open-source dependency CVE analysis |
| Secrets Detection | Gitleaks | Hardcoded secrets and credentials detection |
| Target App | Python Flask | Sample application for pipeline demonstration |

---

## Pipeline Stages

### Stage 1 — Build
- Builds the Flask application into a Docker container image
- Creates a reproducible and portable build artifact
- Uses Docker-in-Docker (dind) service within GitLab runner

### Stage 2 — Test
- Validates Flask application imports and startup
- Ensures application is functional before security scanning
- Acts as a quality gate before proceeding to security stages

### Stage 3 — Security (Shift-Left)
- **Semgrep**: Performs SAST scanning on Python source code for vulnerabilities
- **Trivy**: Scans the filesystem and dependencies for known CVEs
- **Gitleaks**: Detects hardcoded secrets, API keys, and credentials in source code
- **OWASP Dependency Check**: Analyzes third-party libraries for CVE exposure and generates an HTML report

### Stage 4 — Deploy
- Connects to the Azure VM over SSH using sshpass
- Stops and removes any existing running container
- Copies updated application files to the VM
- Rebuilds and runs the updated Docker container
- Application is live and accessible on port 5000

---

## Azure Infrastructure (Provisioned via Terraform)

| Resource | Name | Details |
|---|---|---|
| Resource Group | secureflow-rg | Container for all Azure resources |
| Virtual Network | secureflow-vnet | Address space: 10.0.0.0/16 |
| Subnet | secureflow-subnet | Address prefix: 10.0.1.0/24 |
| Public IP | secureflow-pip | Static, Standard SKU |
| Network Security Group | secureflow-nsg | Allows SSH (22) and App (5000) |
| Network Interface | secureflow-nic | Connects VM to network |
| Virtual Machine | secureflow-vm | Standard_D2s_v3, Ubuntu 22.04 LTS |

---

## Server Configuration (Automated via Ansible)

Ansible automatically provisions the following on the Azure VM without manual SSH:

- System package updates
- Docker CE installation and service enablement
- Docker group assignment for the admin user
- Python 3 and pip installation
- Flask installation
- Application directory creation at /opt/secureflow

---

## Project Structure

```
secureflow/
├── app/
│   ├── app.py                  Flask web application
│   ├── requirements.txt        Python dependencies
│   └── Dockerfile              Container build instructions
├── terraform/
│   ├── main.tf                 Azure resource definitions
│   ├── providers.tf            Terraform Azure provider config
│   └── variables.tf            Configurable infrastructure variables
├── ansible/
│   ├── playbook.yml            Server configuration automation
│   └── inventory.ini           Target server inventory
├── .gitlab-ci.yml              CI/CD pipeline definition
└── README.md                   Project documentation
```

---

## Setup and Deployment

### Prerequisites

- Microsoft Azure account with active subscription
- GitLab account (free tier)
- Kali Linux or Ubuntu machine
- Terraform, Ansible, Docker, Azure CLI installed

### Step 1 — Clone the Repository

```bash
git clone https://gitlab.com/JATINJAYASIMHA/secureflow.git
cd secureflow
```

### Step 2 — Login to Azure

```bash
az login
az account show
```

### Step 3 — Provision Infrastructure with Terraform

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Note the output VM public IP address for use in the next steps.

### Step 4 — Configure the VM with Ansible

```bash
cd ansible
ansible-playbook -i inventory.ini playbook.yml
```

### Step 5 — Configure GitLab CI/CD Variables

Go to GitLab project Settings > CI/CD > Variables and add:

| Key | Value |
|---|---|
| VM_IP | Your Azure VM public IP |
| VM_USER | secureflowadmin |
| VM_PASSWORD | Your VM password |

### Step 6 — Push Code to Trigger Pipeline

```bash
git add .
git commit -m "Initial deployment"
git push origin main
```

The pipeline will automatically trigger and run all four stages.

---

## Security Controls Implemented

- **Shift-left security**: Vulnerabilities caught before deployment, not after
- **Network segmentation**: Azure NSG restricts inbound traffic to only required ports
- **Container isolation**: Application runs inside Docker container, not directly on host
- **Dependency vulnerability tracking**: OWASP Dependency Check generates CVE reports
- **Secrets detection**: Gitleaks prevents credential leakage in source code
- **Static analysis**: Semgrep identifies insecure code patterns before runtime
- **Infrastructure as Code**: Terraform ensures consistent, version-controlled, auditable infrastructure
- **Configuration automation**: Ansible eliminates manual configuration drift

---

## Application Endpoints

| Endpoint | Method | Response |
|---|---|---|
| / | GET | Application status and health message |
| /health | GET | Health check for monitoring |

---

## Author

**Jatin Jayasimha V N**  
M.Tech Cybersecurity, BMS Institute of Technology and Management  
Bengaluru, India
