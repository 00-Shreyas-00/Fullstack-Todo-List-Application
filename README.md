# 𝐅𝐮𝐥𝐥 𝐒𝐭𝐚𝐜𝐤 𝐓𝐨𝐝𝐨 𝐋𝐢𝐬𝐭 𝐀𝐩𝐩𝐥𝐢𝐜𝐚𝐭𝐢𝐨𝐧 🚀

# Infrastructure-Automated Full-Stack Task Application

![Node.js](https://img.shields.io/badge/Node.js-Express.js-Green?logo=nodedotjs)
![MongoDB](https://img.shields.io/badge/MongoDB-Database-47A248?logo=mongodb)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform)
![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED?logo=docker)

A robust, enterprise-grade Task Management platform engineered with Node.js, Express, and MongoDB. Infrastructure management is codified using **Terraform** for repeatable deployment across cloud environments.

---

## ✨ Features & Functional Scope

* **Complete CRUD Engine:** Task creation, priority assignments, dynamic updates, and soft/hard deletions.
* **Categorization & Filtering:** Filter tasks by completion status, urgency levels, and scheduled due dates.
* **Environment-Aware Configuration:** Centralized environment control to switch seamlessly between development and production database profiles.
* **Containerized Deployment:** Dockerized runtime with orchestration scripts for unified execution.

---

## 🛠 Tech Stack

* **Backend:** Node.js, Express.js, EJS Templating
* **Database & ORM:** MongoDB, Mongoose
* **Infrastructure as Code (IaC):** Terraform (AWS Provisioning)
* **DevOps Tools:** Docker, Docker Compose, Git

---

## 📁 Repository Structure

```text
.
├── assets/                  # Static stylesheets, scripts, and media
├── config/                  # Mongoose DB connector and environment management
├── controllers/             # Express API route controllers
├── models/                  # MongoDB schemas and data models
├── routes/                  # Express route definitions
├── terraform/               # Infrastructure as Code (AWS EC2 / Security Groups)
├── views/                   # EJS layouts and interface partials
├── Dockerfile               # Container spec for the application server
├── docker-compose.yml       # Docker environment orchestrator
└── index.js                 # Express server entrypoint
```

<br/>
<p align="center">
<img src="https://user-images.githubusercontent.com/76626529/185441736-3de3ccec-045d-42b2-9533-b786fdf12e02.png">
</p>

## 🚀 Environment Setup & Local Execution
1. Prerequisites
Node.js (v18+)

Local or Remote MongoDB instance

Docker Desktop (optional)

2. Configuration
Create a .env file in the root directory following ENV_FORMAT.json:

```Code snippet
PORT=8000
ENVIRONMENT=development
DEPLOYMENT=local
MONGODB_URI=mongodb://localhost:27017/todo_db
```

3. Execution via Docker (Fastest)
```Bash
docker-compose up -d
```
4. Local CLI Setup

```Bash
# Install dependencies
npm install

# Run development server
npm start
Access application at http://localhost:8000.
```
## ☁️ Infrastructure as Code (Terraform)
The terraform/ directory provisions the required AWS cloud host automatically:

```Bash
cd terraform

# Initialize Terraform plugins
terraform init

# Plan infrastructure changes
terraform plan

# Deploy infrastructure to AWS
terraform apply --auto-approve
```
I hope you like the project. Thanks for reading :)
