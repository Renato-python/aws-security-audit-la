# aws-security-audit-la
Modular Terraform IaC lab provisioning an IP-restricted vulnerable AWS EC2 target for OpenVAS &amp; Nmap security auditing.
Hybrid AWS Security & Vulnerability Audit Lab (Terraform + Kali/OpenVAS)

Modular Infrastructure-as-Code (IaC) deployment for an IP-restricted vulnerable target environment on AWS, engineered for external vulnerability scanning and penetration testing labs.

1. Overview: What Is It and What Problem Does It Solve?

This project provisions a Controlled Cloud Target Lab on AWS using modular Terraform files (providers.tf, variables.tf, network.tf, main.tf, outputs.tf). It solves a common challenge in Cybersecurity training and DevSecOps validation: testing enterprise vulnerability scanners (OpenVAS / Greenbone and Nmap running on a local Kali Linux VM) against realistic cloud workloads without exposing vulnerable services to the public internet or incurring high NAT Gateway costs.
Engineering Differentiator (Cloud Security + Networking + DevOps): Instead of opening security groups to 0.0.0.0/0 or leaving static CIDR rules hardcoded, the Terraform configuration dynamically queries the analyst's current public IP at runtime and locks all ingress rules strictly to that /32 address.

2. Hybrid Architecture & Attack Surface

Mostrar código
Baixar SVG do diagrama

Repository Structure


File	Responsibility
providers.tf
	Configures Terraform version constraints, AWS provider, HTTP provider, and default resource tags.
variables.tf
	Defines customizable inputs (aws_region, vpc_cidr, instance_type, root_volume_size).
terraform.tfvars
	Stores default environment values for reproducible one-command deployments.
network.tf
	Provisions the VPC, public/private subnets, Internet Gateway, route tables, dynamic IP lookup, and /32 locked Security Group.
main.tf
	Fetches the latest Ubuntu 22.04 LTS AMI and provisions the t3.small EC2 target with automated user_data bootstrapping.
outputs.tf
	Outputs target_public_ip, target_private_ip, authorized_analyst_ip, and direct service URLs.


3. Step-by-Step Deployment & Auditing Workflow


Prerequisites

• Terraform (>= 1.5.0) and AWS CLI configured locally (aws configure)
• Kali Linux VM (VirtualBox) with OpenVAS (GVM) and Nmap installed

Step 1: Deploy the AWS Target Environment

Initialize Terraform, format/validate the modular files, and provision the target instance:
bash
terraform init
terraform fmt
terraform validate
terraform apply -auto-approve
Use o código com cuidado.
Note the target_public_ip displayed in the outputs and wait ~3 minutes for user_data to finish pulling and starting the Docker containers.

Step 2: Verify Exposed Attack Surface (Kali Linux)

From your Kali Linux VM, run an initial service and version enumeration scan against target_public_ip:
bash
nmap -sV -sC -p 21,22,80,443,3000 <target_public_ip>
Use o código com cuidado.

Step 3: Run Full Vulnerability Assessment (OpenVAS / GVM)

1. Start the Greenbone Vulnerability Management service on Kali (sudo gvm-start) and open https://127.0.0.1:9392.
2. Navigate to Scans -> Tasks -> Task Wizard.
3. Enter <target_public_ip> and click Start Scan.
4. Review detected findings across network services (Anonymous FTP, SSH algorithms, self-signed X.509 certificate) and web applications (DVWA & OWASP Juice Shop).

4. Governance, Authorization & Cost Cleanup

• AWS Penetration Testing Compliance: All scans are strictly restricted to resources owned within your AWS account and must comply with the AWS Customer Support Policy for Penetration Testing (no DoS/DDoS or bandwidth flooding).
• Zero Idle Cost Cleanup: Always destroy the infrastructure immediately after completing your lab session:
bash
terraform destroy -auto-approve
Use o código com cuidado.
5. Future Enhancements & Production Roadmap

While this lab currently uses local Terraform state for rapid single-analyst provisioning and teardown, the architecture is designed to scale into a multi-engineer team workflow with the following planned upgrades:
• Remote State Management (Amazon S3): Migrate terraform.tfstate to a versioned, AES-256 encrypted S3 bucket to centralize infrastructure state and prevent accidental data loss.
• State Locking (Amazon DynamoDB): Implement a DynamoDB lock table (LockID) to prevent concurrent terraform apply executions from corrupting the state file.
• CI/CD Security Pipeline (GitHub Actions): Automate terraform fmt, terraform validate, and static IaC security scanning (tfsec / Checkov) on every pull request before deployment.