# BÁO CÁO TIẾN ĐỘ TUẦN 1

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Môn học:** Cloud Computing, Đợt 2, HK1 2026-2027
- **Mã môn học:** 261CLCO332779_04
- **Giảng viên hướng dẫn:** Huỳnh Xuân Phụng

| Họ và tên | MSSV | Vai trò |
|---|---|---|
| Đoàn Thanh Liêm | 24110270 | Thiết kế kiến trúc mạng Dual-Stack, vẽ sơ đồ, triển khai tài nguyên nền tảng trên AWS Learner Lab, GitHub và viết báo cáo |

## 1. LINK GITHUB CỦA NHÓM
Repository: https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc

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
│   └── dualstack-vpc.yaml              (tuần 3)
├── scripts/
│   ├── .gitkeep
│   └── ipv6_connectivity_tests.sh      (tuần 2-4)
└── evidence/
    ├── week1/
    │   ├── vpc-resource-map.jpg
    │   ├── subnets-dualstack.png
    │   ├── eigw-created.png
    │   └── iam-labrole.jpg
    ├── week2/                          (tuần 2)
    ├── week3/                          (tuần 3)
    └── week4/                          (tuần 4)
```

| Thư mục | Mục đích |
|---|---|
| `diagrams/` | Lưu sơ đồ kiến trúc hệ thống Dual-Stack IPv4/IPv6 VPC (file Draw.io và ảnh PNG). |
| `docs/` | Lưu tài liệu nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6, báo cáo tiến độ tuần và báo cáo cuối kỳ. |
| `iac/` | Lưu các tệp cấu hình Infrastructure as Code (CloudFormation) ở Tuần 3. |
| `scripts/` | Lưu các script kiểm thử kết nối IPv4/IPv6 (`curl -6`, `dig AAAA`, `ping6`). |
| `evidence/` | Lưu ảnh chụp màn hình AWS Console/CLI làm minh chứng theo từng tuần. |

## 2. MINH CHỨNG CÔNG VIỆC TUẦN 1

### 2.1. Đoàn Thanh Liêm
- Khởi tạo GitHub và cấu trúc thư mục: [Repo GitHub](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc)
- Nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6 và dịch vụ chưa hỗ trợ IPv6: [week1_services_and_ipv6_comparison.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/week1_services_and_ipv6_comparison.md)
- Thiết kế kiến trúc hệ thống và sơ đồ: [Sơ đồ kiến trúc (architecture.png)](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.png)
- Tạo DualStack-VPC, 4 Subnets, IGW, EIGW, Route Tables, kiểm tra `LabRole` và gắn tag Project/Owner trên AWS Learner Lab (`us-east-1`, Account `0373-3194-4818`):
  [Ảnh 1: VPC Resource Map](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/vpc-resource-map.jpg),
  [Ảnh 2: 4 Dual-Stack Subnets](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/subnets-dualstack.png),
  [Ảnh 3: Egress-Only IGW](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/eigw-created.png),
  [Ảnh 4: IAM LabRole](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/iam-labrole.jpg)

### 2.2. Lịch sử commit GitHub
- Link lịch sử commit: [Lịch sử commit](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main)

## 3. BÁO CÁO TIẾN ĐỘ TUẦN 1

| Mốc thời gian | Công việc / dịch vụ AWS | Hoàn thành | Giờ ước tính | Minh chứng |
|---|---|---|---|---|
| 05/12 | Đối chiếu đề bài, ràng buộc AWS Learner Lab (us-east-1, LabRole, giới hạn EC2/EBS) và lập kế hoạch 4 tuần. | Đã xong | 1,0 | [README.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/README.md) |
| 08/12 | Nghiên cứu IPv6 trên VPC, Egress-Only IGW, Dual-Stack ALB, Route 53 (AAAA) và các dịch vụ chưa hỗ trợ IPv6. | Đã xong | 2,0 | [Tài liệu IPv4/IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/week1_services_and_ipv6_comparison.md) |
| 10/12 | Thiết kế quy hoạch dải IP (10.0.0.0/16 & /56 IPv6) và vẽ sơ đồ kiến trúc v1. | Đã xong | 1,5 | [architecture.png](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.png) |
| 11/12 | Tạo DualStack-VPC (`vpc-02fa60c2df4cb1edb`), 4 Subnets (`/24` & `/64`), DualStack-IGW, DualStack-EIGW, Public-RT, Private-RT, kiểm tra `LabRole` và gắn tag Project/Owner. | Đã xong | 3,0 | [Ảnh 1](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/vpc-resource-map.jpg), [Ảnh 2](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/subnets-dualstack.png), [Ảnh 3](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/eigw-created.png), [Ảnh 4](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/iam-labrole.jpg) |
| 11/12 | Khởi tạo repo GitHub, tổ chức thư mục và đẩy toàn bộ tài liệu, sơ đồ, minh chứng Tuần 1. | Đã xong | 1,0 | [Lịch sử commit](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main) |

**Tổng thời lượng: 8,5 giờ.**

## 4. KẾ HOẠCH DỰ KIẾN TUẦN 2
Từ 12/12 đến 18/12/2026. Mục tiêu là triển khai các tính năng cốt lõi trên AWS Learner Lab và kiểm thử từng thành phần.

| Công việc dự kiến | Số giờ dự kiến |
|---|---|
| Cấu hình Security Groups cho ALB và EC2 hỗ trợ cả IPv4 (`0.0.0.0/0`) và IPv6 (`::/0`). | 1,5 |
| Triển khai EC2 instances (`t3.micro`, gắn `LabInstanceProfile`) có địa chỉ IPv6 trong Private Subnets và kiểm thử outbound IPv6 qua Egress-Only IGW. | 2,5 |
| Triển khai Target Group và Dual-Stack Application Load Balancer (ALB) trên 2 Public Subnets. | 2,0 |
| Tạo Route 53 Private Hosted Zone gắn với VPC, thêm bản ghi `AAAA` (IPv6) & `A` (IPv4) và kiểm thử phân giải tên miền nội bộ. | 1,5 |
| Lưu minh chứng kết nối IPv6, dọn dẹp tài nguyên tính phí theo giờ sau phiên làm việc, commit GitHub và nộp BC Tuần 2. | 1,0 |
| **Tổng** | **8,5** |

## 5. KHAI BÁO SỬ DỤNG TRÍ TUỆ NHÂN TẠO
- **Công cụ và mô hình sử dụng:** Sinh viên sử dụng Antigravity (Gemini 4).
- **Phạm vi sử dụng AI:**
  1. Hỗ trợ tra cứu, tổng hợp bảng so sánh IPv4/IPv6 trên AWS và danh sách các dịch vụ chưa hỗ trợ IPv6.
  2. Hỗ trợ rà soát thông số cấu hình khi thao tác trên AWS Console.
- **Phần việc và trách nhiệm của sinh viên:**
  - **Đoàn Thanh Liêm:** Tự thiết kế kiến trúc, vẽ sơ đồ, viết báo cáo tiến độ và trực tiếp thao tác khởi tạo DualStack-VPC, 4 Subnets, IGW, EIGW, Route Tables, gắn tag trên AWS Learner Lab (`us-east-1`), chụp ảnh minh chứng và nắm vững từng thông số cấu hình để giải trình khi vấn đáp.
