# Thiết kế Dual-Stack IPv4/IPv6 VPC trên AWS Learner Lab

- **Môn học:** Cloud Computing (Đợt 2 – HK1 2026–2027)
- **Mã môn học:** `261CLCO332779_04`
- **Giảng viên hướng dẫn (GVHD):** Huỳnh Xuân Phụng
- **Sinh viên thực hiện:** Đoàn Thanh Liêm (`24110270`)
- **AWS Account ID:** `0373-3194-4818`
- **Region:** `us-east-1` (N. Virginia)

## Tổng quan đồ án (Phase 1)
Kho lưu trữ này chứa bản thiết kế kiến trúc, cấu hình triển khai trên AWS Learner Lab, kịch bản kiểm thử kết nối IPv6, tệp IaC CloudFormation và báo cáo tiến độ 4 tuần cho đề tài **Designing a Dual-Stack IPv4/IPv6 VPC**:
- **Dual-Stack VPC** (`10.0.0.0/16` và `2600:1f18:7516:ec00::/56`) trải qua 2 Availability Zones (`us-east-1a`, `us-east-1b`)
- **2 Public Subnets** (`10.0.1.0/24`, `10.0.2.0/24`) và **2 Private Subnets** (`10.0.11.0/24`, `10.0.12.0/24`) kèm dải IPv6 `/64`
- **Internet Gateway (IGW)** phục vụ lưu lượng hai chiều IPv4/IPv6 cho Public Subnets
- **Egress-Only Internet Gateway (EIGW)** phục vụ lưu lượng đi ra (outbound-only) IPv6 cho Private Subnets
- **Dual-Stack Application Load Balancer (ALB)**, **IPv6 Target Group** và **EC2 instances** (`t3.micro`, `LabInstanceProfile`, bật `EnablePrimaryIpv6`)
- **Route 53 Private Hosted Zone** (`dualstack.internal`) với bản ghi `AAAA` (IPv6) và `A` (IPv4)
- **Giám sát & Bảo mật:** Thu hẹp SSH trên `Bastion-SG` về `/32`, bật **VPC Flow Logs** đẩy về **Amazon S3** (khắc phục giới hạn `Access error` của `LabRole` với CloudWatch Logs), **CloudWatch Alarm** & **CloudWatch Dashboard**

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
│   ├── weekly_report_week2.md
│   ├── weekly_report_week3.md
│   ├── weekly_report_week4.md
│   └── final_report.md
├── iac/
│   └── dualstack-vpc.yaml
├── scripts/
│   └── ipv6_connectivity_tests.sh
└── evidence/
    ├── week1/
    ├── week2/
    ├── week3/
    └── week4/
```

## Hướng dẫn triển khai lại (Deploy) bằng CloudFormation
Toàn bộ hạ tầng đồ án có thể dựng lại tự động trên AWS Learner Lab (`us-east-1` hoặc `us-west-2`) bằng tệp [iac/dualstack-vpc.yaml](iac/dualstack-vpc.yaml):

1. Mở **AWS Academy Learner Lab → Start Lab → AWS Console** (chọn Region `us-east-1`).
2. Vào **CloudFormation → Create stack → With new resources (standard)**.
3. Chọn **Upload a template file** và tải lên tệp `iac/dualstack-vpc.yaml`.
4. Nhập **Stack name** (ví dụ `DualStack-VPC-Stack`) và kiểm tra các tham số:
   - `ProjectName`: `DualStack-IPv6-VPC`
   - `OwnerId`: `24110270`
   - `InstanceType`: `t3.micro`
   - `KeyName`: `vockey`
   - `InstanceProfileName`: `LabInstanceProfile`
   - `AllowedSshCidr`: `<IP_của_bạn>/32`
5. Bấm **Next → Submit** và đợi trạng thái chuyển sang `CREATE_COMPLETE` (~3–5 phút).
6. Chạy kiểm thử kết nối bằng [scripts/ipv6_connectivity_tests.sh](scripts/ipv6_connectivity_tests.sh) từ EC2 trong VPC (qua SSM Session Manager).

## Hướng dẫn dọn dẹp tài nguyên (Clean up)
Sau mỗi phiên thực hành hoặc khi kết thúc đồ án, thực hiện dọn dẹp theo thứ tự để tránh phát sinh chi phí giờ:

1. **Nếu triển khai bằng CloudFormation:**
   - Vào **S3 → `FlowLogsS3Bucket`** (xem tên bucket ở tab `Outputs` của stack) → bấm **Empty** để làm rỗng bucket.
   - Vào **CloudFormation** → chọn stack `DualStack-VPC-Stack` → bấm **Delete**.
2. **Nếu triển khai thủ công trên Console:**
   - **EC2 Instances:** Chọn các máy EC2 → **Instance state → Terminate instance**.
   - **ALB & Target Group:** Xóa `DualStack-ALB` trước, sau đó xóa `DualStack-Web-TG`.
   - **VPC Flow Logs & S3:** Xóa Flow Log trong `DualStack-VPC`, sau đó **Empty → Delete** S3 bucket `dualstack-vpc-flowlogs-24110270`.
   - **Route 53:** Xóa các bản ghi `A`/`AAAA` trong `dualstack.internal`, rồi xóa Hosted Zone.
   - **VPC (tùy chọn):** Xóa EIGW, detach và xóa IGW, xóa 4 Subnets, Security Groups và `DualStack-VPC`.

## Ràng buộc môi trường AWS Learner Lab
- **Region:** Chỉ sử dụng `us-east-1` hoặc `us-west-2`.
- **IAM:** Chỉ sử dụng `LabRole` / `LabInstanceProfile` có sẵn (không tạo IAM user/role mới).
- **EC2 & EBS:** Chỉ dùng `nano` đến `large` (`t3.micro`), EBS tối đa 100 GB (`gp2`/`gp3`).
- **Tag bắt buộc:** `Project=DualStack-IPv6-VPC`, `Owner=24110270`.

## Liên kết Google Drive (Báo cáo cuối kỳ, Video Demo & Gói nộp `P699_24110270`)
- **Thư mục gói nộp đầy đủ (`P699_24110270`):** https://drive.google.com/drive/folders/1qWmesmhPkwJ3y_0tln9aNLr-qxtFmwxW
- **Báo cáo tổng kết cuối kỳ (PDF, 30 trang):** https://drive.google.com/file/d/1_QheIzk4D2OI3Isi2aymgq02CCCEclKJ/view
- **Báo cáo tổng kết cuối kỳ (DOCX):** https://drive.google.com/file/d/11zQCOXlfmIrve3lmE3mfa0IWbp9581St/view
- **Video Demo live trên AWS (`06:44`, `14.1 MB`):** https://drive.google.com/file/d/1TyW7ahwJF-BUvgQl8cpGy0_iWye1ieA9/view
- **Gói nén cuối kỳ (`P699_24110270.zip`, `27.99 MB`):** https://drive.google.com/file/d/1At8NzWhKlRphYFL8oknoNe124F_HTE1r/view

## Khai báo sử dụng AI
Trợ lý AI được sử dụng để tham khảo tài liệu hỗ trợ IPv6 trên AWS, gợi ý khung CloudFormation/script kiểm thử và rà soát thông số báo cáo. Toàn bộ tài nguyên AWS đều được triển khai và kiểm thử trực tiếp trên AWS Academy Learner Lab.
