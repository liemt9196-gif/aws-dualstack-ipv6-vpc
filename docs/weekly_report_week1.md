# BÁO CÁO TIẾN ĐỘ TUẦN 1

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Môn học:** Cloud Computing, Đợt 2, HK1 2026-2027
- **Giảng viên hướng dẫn:** Huỳnh Xuân Phụng

| Họ và tên | MSSV | Vai trò |
|---|---|---|
| *(Điền họ tên)* | 24110270 | Thiết kế kiến trúc mạng Dual-Stack, vẽ sơ đồ, triển khai tài nguyên nền tảng trên AWS Learner Lab, GitHub và viết báo cáo |

## 1. LINK GITHUB CỦA NHÓM
Repository: https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc

```text
aws-dualstack-ipv6-vpc/
├── README.md
├── diagrams/
│   ├── architecture.svg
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
│   └── ipv6_connectivity_tests.sh      (tuần 2-4)
└── evidence/
    ├── week1/
    │   ├── vpc-resource-map.jpg
    │   └── eigw-created.png
    ├── week2/                          (tuần 2)
    ├── week3/                          (tuần 3)
    └── week4/                          (tuần 4)
```

| Thư mục | Mục đích |
|---|---|
| `diagrams/` | Lưu sơ đồ kiến trúc hệ thống Dual-Stack IPv4/IPv6 VPC. |
| `docs/` | Lưu tài liệu nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6, báo cáo tiến độ tuần và báo cáo cuối kỳ. |
| `iac/` | Lưu tệp cấu hình Infrastructure as Code (CloudFormation) ở Tuần 3. |
| `scripts/` | Lưu script kiểm thử kết nối IPv4/IPv6 (`curl -6`, `dig AAAA`, `ping6`). |
| `evidence/` | Lưu ảnh chụp màn hình AWS Console/CLI làm minh chứng theo từng tuần. |

## 2. MINH CHỨNG CÔNG VIỆC TUẦN 1
- Khởi tạo GitHub và cấu trúc thư mục: [Repo GitHub](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc)
- Nghiên cứu dịch vụ AWS, so sánh IPv4/IPv6 và dịch vụ chưa hỗ trợ IPv6: [week1_services_and_ipv6_comparison.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/week1_services_and_ipv6_comparison.md)
- Thiết kế kiến trúc và xuất sơ đồ PNG: [architecture.png](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.png)
- Tạo DualStack-VPC, 4 Subnets, IGW, EIGW, Route Tables và gắn tag Project/Owner trên AWS Learner Lab (`us-east-1`, Account `0373-3194-4818`):
  [Ảnh 1: VPC Resource Map](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/vpc-resource-map.jpg),
  [Ảnh 2: Egress-Only IGW & Tags](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/eigw-created.png)
- Lịch sử commit GitHub: [Commits](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main)

## 3. BÁO CÁO TIẾN ĐỘ TUẦN 1

| Mốc thời gian | Công việc / dịch vụ AWS | Hoàn thành | Giờ ước tính | Minh chứng |
|---|---|---|---|---|
| 05/12 | Đối chiếu đề bài, ràng buộc AWS Learner Lab (us-east-1, LabRole) và lập kế hoạch 4 tuần. | Đã xong | 1,0 | [README.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/README.md) |
| 08/12 | Nghiên cứu IPv6 trên VPC, Egress-Only IGW, Dual-Stack ALB, Route 53 (AAAA) và dịch vụ chưa hỗ trợ IPv6. | Đã xong | 2,0 | [Tài liệu IPv4/IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/week1_services_and_ipv6_comparison.md) |
| 10/12 | Thiết kế quy hoạch dải IP (10.0.0.0/16 & /56 IPv6) và vẽ sơ đồ kiến trúc v1. | Đã xong | 1,5 | [architecture.png](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.png) |
| 11/12 | Tạo DualStack-VPC (`vpc-02fa60c2df4cb1edb`), 4 Subnets, IGW, EIGW, Route Tables và gắn tag Project/Owner. | Đã xong | 3,0 | [Ảnh 1](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/vpc-resource-map.jpg), [Ảnh 2](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week1/eigw-created.png) |
| 11/12 | Khởi tạo repo GitHub, tổ chức thư mục và đẩy tài liệu, sơ đồ, minh chứng Tuần 1. | Đã xong | 1,0 | [Commits](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main) |

**Tổng thời lượng: 8,5 giờ.**

## 4. KẾ HOẠCH DỰ KIẾN TUẦN 2 (12/12 – 18/12/2026)

| Công việc dự kiến | Số giờ dự kiến |
|---|---|
| Cấu hình Security Groups cho ALB và EC2 hỗ trợ cả IPv4 (0.0.0.0/0) và IPv6 (::/0). | 1,5 |
| Triển khai EC2 (`t3.micro`, `LabInstanceProfile`) có IPv6 trong Private Subnets và test outbound IPv6 qua EIGW. | 2,5 |
| Triển khai Target Group và Dual-Stack ALB trên 2 Public Subnets. | 2,0 |
| Tạo Route 53 Private Hosted Zone gắn VPC, thêm bản ghi AAAA & A và test phân giải nội bộ. | 1,5 |
| Lưu minh chứng kết nối IPv6, dọn dẹp tài nguyên, commit GitHub và nộp BC Tuần 2. | 1,0 |
| **Tổng** | **8,5** |

## 5. KHAI BÁO SỬ DỤNG TRÍ TUỆ NHÂN TẠO
- **Công cụ và mô hình sử dụng:** Antigravity (Gemini 4).
- **Phạm vi sử dụng AI:**
  1. Hỗ trợ tra cứu, tổng hợp bảng so sánh IPv4/IPv6 trên AWS và danh sách dịch vụ chưa hỗ trợ IPv6.
  2. Hỗ trợ rà soát thông số cấu hình khi thao tác trên AWS Console.
- **Phần việc và trách nhiệm của sinh viên:** Thiết kế kiến trúc, vẽ sơ đồ, viết báo cáo tiến độ và trực tiếp triển khai toàn bộ DualStack-VPC, 4 Subnets, IGW, EIGW, Route Tables và gắn tag trên AWS Learner Lab (`us-east-1`), chụp ảnh minh chứng và nắm vững từng cấu hình để giải trình khi vấn đáp.
