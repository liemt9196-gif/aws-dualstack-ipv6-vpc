# Designing a Dual-Stack IPv4/IPv6 VPC (AWS Learner Lab)

- **Course:** Cloud Computing (Đợt 2 – HK1 2026–2027)
- **Instructor (GVHD):** Huỳnh Xuân Phụng
- **Student / Owner:** `24110270`
- **AWS Account ID:** `0373-3194-4818`
- **Region:** `us-east-1` (N. Virginia)

## Project Overview (Phase 1)
Architecture design, AWS Learner Lab implementation, IPv6 connectivity tests, IaC templates, and weekly progress reports for building a **Dual-Stack IPv4/IPv6 VPC** on AWS:
- **Dual-Stack VPC** (`10.0.0.0/16` + `2600:1f18:7516:ec00::/56`) across 2 Availability Zones (`us-east-1a`, `us-east-1b`)
- **2 Public Subnets** + **2 Private Subnets** (`/24` IPv4 + `/64` IPv6)
- **Internet Gateway (IGW)** for bidirectional IPv4/IPv6 in Public Subnets
- **Egress-Only Internet Gateway (EIGW)** for outbound-only IPv6 in Private Subnets
- **Dual-Stack Application Load Balancer (ALB)** & **EC2 instances** (`t3.micro`, `LabInstanceProfile`)
- **Route 53 Private Hosted Zone** with `AAAA` (IPv6) and `A` (IPv4) records

## Full Project Structure (4 Weeks)
```text
aws-dualstack-ipv6-vpc/
├── README.md
├── diagrams/
│   ├── architecture.svg
│   └── architecture.png
├── docs/
│   ├── week1_services_and_ipv6_comparison.md
│   ├── weekly_report_week1.md
│   ├── weekly_report_week2.md          (planned)
│   ├── weekly_report_week3.md          (planned)
│   ├── weekly_report_week4.md          (planned)
│   └── final_report.md                 (planned)
├── iac/
│   ├── .gitkeep
│   └── dualstack-vpc.yaml              (planned - Week 3 CloudFormation)
├── scripts/
│   └── ipv6_connectivity_tests.sh      (planned - Week 2/4 test scripts)
└── evidence/
    ├── week1/
    │   ├── vpc-resource-map.jpg
    │   └── eigw-created.png
    ├── week2/                          (planned - EC2, ALB, Route 53 AAAA)
    ├── week3/                          (planned - CloudWatch, IaC stack)
    └── week4/                          (planned - Final tests, Cost report)
```

| Thư mục | Mục đích |
|---|---|
| `diagrams/` | Sơ đồ kiến trúc hệ thống Dual-Stack IPv4/IPv6 VPC. |
| `docs/` | Tài liệu nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6, báo cáo tuần và báo cáo cuối kỳ. |
| `iac/` | Tệp cấu hình Infrastructure as Code (CloudFormation template). |
| `scripts/` | Script kiểm thử kết nối IPv4/IPv6 (`curl -6`, `dig AAAA`, `ping6`). |
| `evidence/` | Ảnh chụp màn hình AWS Console/CLI (Account ID, Region, thời gian) theo từng tuần. |

## AWS Learner Lab Constraints
- Regions: `us-east-1` / `us-west-2` only
- IAM: Existing `LabRole` / `LabInstanceProfile` only (no new IAM users/roles)
- EC2: `nano` to `large` (`t3.micro`), EBS ≤ 100 GB (`gp2`/`gp3`)
- Mandatory Tags: `Project=DualStack-IPv6-VPC`, `Owner=24110270`

## AI Usage Disclosure
AI assistant was used for reference when looking up AWS IPv6 service support and reviewing AWS Console configuration parameters. All AWS resources were deployed and verified directly on AWS Academy Learner Lab.
