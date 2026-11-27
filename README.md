#  One-Click Automated Observability Infrastructure (VictoriaMetrics & Grafana)

[![Terraform](https://img.shields.io/badge/IaC-Terraform-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Config-Ansible-EE0000?logo=ansible&logoColor=white)](https://www.ansible.com/)
[![Jenkins](https://img.shields.io/badge/CI%2FCD-Jenkins-D24939?logo=jenkins&logoColor=white)](https://www.jenkins.io/)
[![AWS](https://img.shields.io/badge/Cloud-AWS-232F3E?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![VictoriaMetrics](https://img.shields.io/badge/TSDB-VictoriaMetrics-1E88E5?logo=prometheus&logoColor=white)](https://victoriametrics.com/)
[![Grafana](https://img.shields.io/badge/Dashboard-Grafana-F46800?logo=grafana&logoColor=white)](https://grafana.com/)

---

##  Executive Summary

Modern enterprise environments require robust, zero-touch observability setups that can be deployed reproducibly within minutes. 

**`one-click-infra`** is an end-to-end automated platform that provisions cloud infrastructure on **AWS using Terraform**, configures and tunes high-performance **VictoriaMetrics (Time-Series Database)** alongside **Grafana dashboards via Ansible**, and orchestrates the entire lifecycle through a single automated **Jenkins CI/CD Pipeline**.

---

##  Architectural Workflow

```text
[ Developer / SRE ]
        │
        ▼ (One-Click Trigger)
┌────────────────────────────────────────────────────────┐
│                   Jenkins Pipeline                     │
│  ├── Stage 1: Checkout & Code Linting                   │
│  ├── Stage 2: Terraform Init / Plan / Apply (AWS Infra) │
│  ├── Stage 3: Dynamic Inventory Generation              │
│  └── Stage 4: Ansible Playbook Execution                │
└────────────────────────┬───────────────────────────────┘
                         │
        ┌────────────────┴────────────────┐
        ▼ (Provisions Compute & VPC)      ▼ (Configures Software)
┌──────────────────────────────┐   ┌──────────────────────────────┐
│       AWS Infrastructure     │   │      Configuration (Ansible) │
│  • Custom VPC & Subnets      │   │  • Install VictoriaMetrics   │
│  • Restricted Security Groups│──▶│  • Install & Secure Grafana  │
│  • EC2 Observability Host    │   │  • Auto-provision Datasource │
│  • Elastic IP & Route Tables │   │  • Systemd Service Management│
└──────────────────────────────┘   └──────────────┬───────────────┘
                                                  │
                                                  ▼
                                   ┌──────────────────────────────┐
                                   │      Live Monitoring Stack   │
                                   │  • VictoriaMetrics (Port 8428│
                                   │  • Grafana UI (Port 3000)    │
                                   └──────────────────────────────┘
```

---

##  Why VictoriaMetrics instead of Traditional Prometheus?

- **Ultra-Low Resource Footprint:** Consumes up to **7x less RAM** and **4x less CPU** compared to standard Prometheus.
- **High Compression:** Optimized data storage format saves up to **90% disk space**.
- **PromQL Compatibility:** Acts as a drop-in 100% compatible replacement for Prometheus datasources in Grafana.
- **Fast Long-Term Storage (LTS):** Designed specifically for enterprise-scale metric retention without complex clustering overhead.

---

##  Repository Structure

```text
one-click-infra/
├── terraform/                  # Infrastructure as Code (IaC)
│   ├── main.tf                 # EC2, VPC, Route Tables, and EIP definition
│   ├── security_groups.tf      # Granular ingress/egress rules (ports 8428, 3000, 22)
│   ├── variables.tf            # Parameterized instance types, AMI, region
│   └── outputs.tf              # Instance public IP and endpoint URLs
├── ansible/                    # Configuration Management
│   ├── inventory/              # Dynamic or host inventory
│   ├── roles/
│   │   ├── victoriametrics/    # VictoriaMetrics binary download, systemd service, config
│   │   └── grafana/            # Grafana server install, dashboard & datasource provisioning
│   └── site.yaml               # Master playbook executing all roles
├── Jenkinsfile                 # End-to-end automated pipeline definition
└── README.md                   # Technical documentation
```

---

##  How the "One-Click" Automation Works

1. **IaC Deployment (Terraform):**
   - Automatically builds an isolated network with strict security groups allowing access only to the necessary telemetry ports (`8428` for VictoriaMetrics, `3000` for Grafana).
   - Provisions an optimized Linux EC2 instance.

2. **Handshake & Configuration (Ansible):**
   - Jenkins dynamically passes the newly created EC2 public IP to Ansible.
   - Ansible connects over SSH and runs idempotent roles:
     - Downloads and runs **VictoriaMetrics** as a managed `systemd` daemon.
     - Installs **Grafana**, automatically setting up VictoriaMetrics (`http://localhost:8428`) as the default Prometheus datasource without any manual browser clicking.

3. **Validation & Output:**
   - The Jenkins build finishes with clickable endpoint URLs for instant dashboard access.

---

##  How to Run Manually (Local Reproduction)

### Prerequisites
- AWS CLI configured with appropriate IAM credentials (`aws configure`)
- Terraform `>= 1.5.0`
- Ansible `>= 2.14`

### 1. Provision Infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
```

### 2. Configure VictoriaMetrics & Grafana
```bash
cd ../ansible
ansible-playbook -i "<INSTANCE_PUBLIC_IP>," -u ubuntu site.yaml
```

### 3. Access Dashboards
- **VictoriaMetrics Web UI:** `http://<INSTANCE_PUBLIC_IP>:8428`
- **Grafana Dashboard:** `http://<INSTANCE_PUBLIC_IP>:3000` (Default: `admin` / `admin`)

---

##  Security & SRE Best Practices
- **Least-Privilege Security Groups:** Only telemetry ports and secured SSH are exposed.
- **Zero-Downtime Daemonization:** Services are managed through Linux `systemd` with auto-restart policies enabled.
- **Infrastructure as Code Hygiene:** Complete separation of infrastructure provisioning (Terraform) and system configuration (Ansible).

---

##  Author
**Palak Upadhyay**  
- **Role:** Cloud & DevOps / SRE Engineer
