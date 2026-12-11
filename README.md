# Designing a Dual-Stack IPv4/IPv6 VPC (AWS Learner Lab)

- **Course:** Cloud Computing (Đợt 2 – HK1 2026–2027)
- **Instructor (GVHD):** Huỳnh Xuân Phụng
- **Student / Owner:** `24110270`
- **AWS Account ID:** `0373-3194-4818`
- **Region:** `us-east-1` (N. Virginia)

## Project Overview (Phase 1)
This repository contains the architecture design, AWS Learner Lab implementation, connectivity tests, IaC templates, and weekly progress reports for building a **Dual-Stack IPv4/IPv6 VPC** on AWS:
- **Dual-Stack VPC** (`10.0.0.0/16` + `2600:1f18:7516:ec00::/56`) across 2 Availability Zones (`us-east-1a`, `us-east-1b`)
- **2 Public Subnets** + **2 Private Subnets** (`/24` IPv4 + `/64` IPv6)
- **Internet Gateway (IGW)** for bidirectional IPv4/IPv6 in Public Subnets
- **Egress-Only Internet Gateway (EIGW)** for outbound-only IPv6 in Private Subnets
- **Dual-Stack Application Load Balancer (ALB)** & **EC2 instances** (`t3.micro`, `LabInstanceProfile`)
- **Route 53 Private Hosted Zone** with `AAAA` (IPv6) and `A` (IPv4) records

## Repository Structure
- `diagrams/`: Architecture diagram (`architecture.svg`, `architecture.png`)
- `docs/`: Service study, IPv4/IPv6 comparison, and weekly worklogs
- `iac/`: Infrastructure as Code (CloudFormation template — Week 3)
- `evidence/`: AWS Console / CLI screenshots (showing Account ID, Region, and timestamp)

## AWS Learner Lab Constraints
- Regions: `us-east-1` / `us-west-2` only
- IAM: Existing `LabRole` / `LabInstanceProfile` only (no new IAM users/roles)
- EC2: `nano` to `large` (`t3.micro`), EBS ≤ 100 GB (`gp2`/`gp3`)
- Mandatory Tags: `Project=DualStack-IPv6-VPC`, `Owner=24110270`

## AI Usage Disclosure
AI assistant was used as a reference for architecture diagram generation (`diagrams/architecture.svg`), documentation structuring (`docs/`), and step-by-step troubleshooting. All AWS resources were deployed and verified directly on AWS Academy Learner Lab.
