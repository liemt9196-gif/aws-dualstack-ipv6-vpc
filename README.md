# Thiết kế Dual-Stack IPv4/IPv6 VPC trên AWS Learner Lab

- **Môn học:** Cloud Computing (Đợt 2 – HK1 2026–2027)
- **Mã môn học:** `261CLCO332779_04`
- **Giảng viên hướng dẫn (GVHD):** Huỳnh Xuân Phụng
- **Sinh viên thực hiện:** Đoàn Thanh Liêm (`24110270`)
- **AWS Account ID:** `0373-3194-4818`
- **Region:** `us-east-1` (N. Virginia)

## Tổng quan đồ án (Phase 1)
Kho lưu trữ này chứa bản thiết kế kiến trúc, cấu hình triển khai trên AWS Learner Lab, kịch bản kiểm thử kết nối IPv6, tệp IaC và báo cáo tiến độ 4 tuần cho đề tài **Designing a Dual-Stack IPv4/IPv6 VPC**:
- **Dual-Stack VPC** (`10.0.0.0/16` và `2600:1f18:7516:ec00::/56`) trải qua 2 Availability Zones (`us-east-1a`, `us-east-1b`)
- **2 Public Subnets** và **2 Private Subnets** (`/24` IPv4 và `/64` IPv6)
- **Internet Gateway (IGW)** phục vụ lưu lượng hai chiều IPv4/IPv6 cho Public Subnets
- **Egress-Only Internet Gateway (EIGW)** phục vụ lưu lượng đi ra (outbound-only) IPv6 cho Private Subnets
- **Dual-Stack Application Load Balancer (ALB)** và **EC2 instances** (`t3.micro`, `LabInstanceProfile`)
- **Route 53 Private Hosted Zone** với bản ghi `AAAA` (IPv6) và `A` (IPv4)

## Cấu trúc thư mục toàn bộ đồ án (4 tuần)
```text
aws-dualstack-ipv6-vpc/
├── README.md
├── diagrams/
│   ├── architecture.drawio
│   └── architecture.png
├── docs/
│   ├── week1_services_and_ipv6_comparison.md
│   ├── weekly_report_week1.md
│   ├── weekly_report_week2.md          (tuần 2)
│   ├── weekly_report_week3.md          (tuần 3)
│   ├── weekly_report_week4.md          (tuần 4)
│   └── final_report.md                 (tuần 4)
├── iac/
│   ├── .gitkeep
│   └── dualstack-vpc.yaml              (tuần 3 - CloudFormation)
├── scripts/
│   ├── .gitkeep
│   └── ipv6_connectivity_tests.sh      (tuần 2-4)
└── evidence/
    ├── week1/
    │   ├── vpc-resource-map.jpg
    │   ├── subnets-dualstack.png
    │   ├── eigw-created.png
    │   └── iam-labrole.jpg
    ├── week2/                          (tuần 2 - EC2, ALB, Route 53 AAAA)
    ├── week3/                          (tuần 3 - CloudWatch, IaC stack)
    └── week4/                          (tuần 4 - Final tests, Cost report)
```

| Thư mục | Mục đích |
|---|---|
| `diagrams/` | Sơ đồ kiến trúc hệ thống Dual-Stack IPv4/IPv6 VPC (file Draw.io và ảnh PNG). |
| `docs/` | Tài liệu nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6, báo cáo tuần và báo cáo cuối kỳ. |
| `iac/` | Tệp cấu hình Infrastructure as Code (CloudFormation template). |
| `scripts/` | Script kiểm thử kết nối IPv4/IPv6 (`curl -6`, `dig AAAA`, `ping6`). |
| `evidence/` | Ảnh chụp màn hình AWS Console/CLI (Account ID, Region, thời gian) theo từng tuần. |

## Ràng buộc môi trường AWS Learner Lab
- **Region:** Chỉ sử dụng `us-east-1` hoặc `us-west-2`.
- **IAM:** Chỉ sử dụng `LabRole` / `LabInstanceProfile` có sẵn (không tạo IAM user/role mới).
- **EC2 & EBS:** Chỉ dùng `nano` đến `large` (`t3.micro`), EBS tối đa 100 GB (`gp2`/`gp3`).
- **Tag bắt buộc:** `Project=DualStack-IPv6-VPC`, `Owner=24110270`.

## Khai báo sử dụng AI
Trợ lý AI được sử dụng để tham khảo tài liệu hỗ trợ IPv6 trên AWS và rà soát thông số cấu hình trên AWS Console. Toàn bộ tài nguyên AWS đều được triển khai và kiểm thử trực tiếp trên AWS Academy Learner Lab.
