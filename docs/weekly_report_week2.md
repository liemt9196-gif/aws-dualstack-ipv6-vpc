# BÁO CÁO TIẾN ĐỘ TUẦN 2

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Môn học:** Cloud Computing, Đợt 2, HK1 2026-2027
- **Mã môn học:** 261CLCO332779_04
- **Giảng viên hướng dẫn:** Huỳnh Xuân Phụng
- **Khung thời gian Tuần 2:** 12/12/2026 – 18/12/2026

| Họ và tên | MSSV | Vai trò |
|---|---|---|
| Đoàn Thanh Liêm | 24110270 | Triển khai Security Groups IPv4/IPv6, EC2 có IPv6, Dual-Stack ALB + IPv6 Target Group, Route 53 Private Hosted Zone (AAAA/A), kiểm thử kết nối IPv6, cập nhật GitHub và viết báo cáo |

## 1. LINK GITHUB CỦA NHÓM
- Repository: https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc
- Script kiểm thử kết nối IPv6: [scripts/ipv6_connectivity_tests.sh](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/scripts/ipv6_connectivity_tests.sh)
- Lịch sử commit GitHub: [Lịch sử commit](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main)

## 2. MINH CHỨNG CÔNG VIỆC TUẦN 2

### 2.1. Thông số tài nguyên đã triển khai trên AWS Learner Lab (`us-east-1`, Account `0373-3194-4818`)
Tất cả tài nguyên Tuần 2 đều nằm trong `DualStack-VPC` (`vpc-02fa60c2df4cb1edb`), sử dụng `LabRole` / `LabInstanceProfile` và gắn đầy đủ 2 tag bắt buộc `Project=DualStack-IPv6-VPC`, `Owner=24110270`:

1. **Security Groups (hỗ trợ cả IPv4 và IPv6):**
   - `ALB-SG` (`sg-0bf10c93b7a76e1c2`): mở Inbound HTTP (80) cho cả IPv4 (`0.0.0.0/0`) và IPv6 (`::/0`); Outbound All traffic cho `0.0.0.0/0` và `::/0`.
   - `Bastion-SG` (`sg-0b7a0d771666b517c`): mở Inbound SSH (22) để phục vụ kiểm thử; Outbound IPv4/IPv6.
   - `Web-Private-SG` (`sg-0a52d01154b83c938`): chỉ cho phép Inbound HTTP (80) từ `ALB-SG`, SSH (22) và `All ICMP - IPv6` từ `Bastion-SG`; Outbound `0.0.0.0/0` và `::/0` (cho phép Private EC2 gọi ra Internet bằng IPv6 qua EIGW).
   - Minh chứng: [Ảnh 1: ALB-SG IPv4/IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/sg-alb-ipv6.jpg), [Ảnh 2: Web-Private-SG](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/sg-web-private.jpg).

2. **EC2 Instances có địa chỉ IPv6 (`t3.micro`, Amazon Linux 2023, EBS 8 GiB `gp3`, `LabInstanceProfile`):**
   - `Web-EC2-1a` (`i-0bb952beb3228374e`, `Private-Subnet-1a` / `us-east-1a`): Private IPv4 `10.0.11.114`, Primary IPv6 `2600:1f18:7516:ec02:d9a5:27b:db78:a6d8`, không gán Public IPv4.
   - `Web-EC2-2b` (`i-0bda0b03c4984dc85`, `Private-Subnet-2b` / `us-east-1b`): Private IPv4 `10.0.12.32`, Primary IPv6 `2600:1f18:7516:ec03:8fe9:38dc:9b73:57c7`, không gán Public IPv4.
   - `Bastion-Test-1a` (`i-0a34a8bd3d628a57b`, `Public-Subnet-1a` / `us-east-1a`): Private IPv4 `10.0.1.125`, Public IPv4 `98.86.232.119`, IPv6 `2600:1f18:7516:ec00:5210:425f:a9bd:ca4a`.
   - Cả 2 máy Web Private đều cài dịch vụ web Dual-Stack bằng Python 3 qua User Data (lắng nghe trên `[::]:80` với `IPV6_V6ONLY=0` để tiếp nhận cả IPv4 và IPv6 mà không cần tải gói qua IPv4).
   - Minh chứng: [Ảnh 3: Web-EC2-1a IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/ec2-web1-ipv6.jpg), [Ảnh 4: Web-EC2-2b IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/ec2-web2-ipv6.jpg).

3. **Target Group (`IPv6`) và Dual-Stack Application Load Balancer (ALB):**
   - `DualStack-Web-TG`: Target type `Instance`, IP address type `IPv6`, HTTP:80, 2 target `Web-EC2-1a` và `Web-EC2-2b` đều đạt trạng thái `Healthy`. Lưu ý kỹ thuật đã xử lý: khi dùng Target Group kiểu `Instances + IPv6`, AWS yêu cầu bật cờ **Primary IPv6** trên ENI (`eth0`) của từng EC2.
   - `DualStack-ALB`: Scheme `Internet-facing`, IP address type `Dualstack`, triển khai trên 2 Public Subnets (`Public-Subnet-1a`, `Public-Subnet-2b`), gắn `ALB-SG`, Listener `HTTP:80` chuyển tiếp về `DualStack-Web-TG`, DNS `DualStack-ALB-1859277991.us-east-1.elb.amazonaws.com`, trạng thái `Active`.
   - Minh chứng: [Ảnh 5: DualStack-ALB Active](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/alb-dualstack-active.jpg), [Ảnh 6: Target Group Healthy](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/tg-targets-healthy.jpg).

4. **Route 53 Private Hosted Zone (`dualstack.internal`) và bản ghi `AAAA` / `A`:**
   - Tạo Private Hosted Zone `dualstack.internal` liên kết với `DualStack-VPC` (`us-east-1`) cùng 6 bản ghi:
     - `web1.dualstack.internal`: bản ghi `AAAA` (`2600:1f18:7516:ec02:d9a5:27b:db78:a6d8`) và `A` (`10.0.11.114`).
     - `web2.dualstack.internal`: bản ghi `AAAA` (`2600:1f18:7516:ec03:8fe9:38dc:9b73:57c7`) và `A` (`10.0.12.32`).
     - `app.dualstack.internal`: bản ghi `AAAA` Alias và `A` Alias trỏ tới `dualstack.dualstack-alb-1859277991.us-east-1.elb.amazonaws.com`.
   - Minh chứng: [Ảnh 7: Route 53 Private Hosted Zone AAAA/A](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/route53-private-zone-aaaa.jpg).

5. **Kết quả kiểm thử kết nối IPv4/IPv6 thực tế (`17/12/2026`):**
   - **Phân giải DNS nội bộ (`dig AAAA` / `dig A`):** `web1`, `web2` và `app.dualstack.internal` trả về đầy đủ cả địa chỉ IPv6 và IPv4.
   - **Dual-Stack ALB qua IPv4 (`curl -4`) và IPv6 (`curl -6`):** cả hai giao thức đều cân bằng tải luân phiên giữa `Web-EC2-1a` (`us-east-1a`) và `Web-EC2-2b` (`us-east-1b`), ghi nhận chính xác `X-Forwarded-For` là IPv4 (`98.86.232.119`) và IPv6 (`2600:1f18:7516:ec00:5210:425f:a9bd:ca4a`).
   - **ICMPv6 nội bộ VPC (`ping -6 web1.dualstack.internal`):** 2/2 gói tin thành công (`0% packet loss`, độ trễ trung bình `0.607 ms`).
   - **Outbound IPv6 qua Egress-Only IGW từ `Web-EC2-1a` (`Private-Subnet-1a`):** `curl -6 https://ipv6.icanhazip.com` trả về đúng IPv6 của máy (`2600:1f18:7516:ec02:d9a5:27b:db78:a6d8`), `ping -6 ipv6.google.com` đạt `0% packet loss` (`avg 1.669 ms`). Ngược lại, `curl -4 https://ipv4.icanhazip.com` bị timeout đúng theo thiết kế Private Subnet chỉ định tuyến IPv6 outbound qua EIGW và không tốn phí NAT Gateway.
   - Minh chứng: [Ảnh 8: Test ALB & Route 53 IPv6](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-alb-route53-ipv6.jpg), [Ảnh 9: Test EIGW từ Private EC2](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-eigw-private-ec2.jpg).

## 3. BÁO CÁO TIẾN ĐỘ TUẦN 2

| Mốc thời gian | Công việc / dịch vụ AWS | Hoàn thành | Giờ ước tính | Minh chứng |
|---|---|---|---|---|
| 14/12 | Thiết kế tập luật Security Groups cho Dual-Stack (IPv4/IPv6) và chuẩn bị User Data dịch vụ web Dual-Stack cho Private Subnet không có NAT IPv4. | Đã xong | 1,5 | [sg-alb-ipv6.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/sg-alb-ipv6.jpg) |
| 17/12 | Tạo `ALB-SG`, `Bastion-SG`, `Web-Private-SG` trên `DualStack-VPC` và triển khai 3 EC2 (`Web-EC2-1a`, `Web-EC2-2b`, `Bastion-Test-1a`) có IPv6, gắn `LabInstanceProfile` và tag bắt buộc. | Đã xong | 2,5 | [ec2-web1-ipv6.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/ec2-web1-ipv6.jpg), [ec2-web2-ipv6.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/ec2-web2-ipv6.jpg) |
| 17/12 | Bật Primary IPv6 trên ENI cho 2 EC2 Web, tạo Target Group `DualStack-Web-TG` (`IPv6`) và `DualStack-ALB` trên 2 Public Subnets. | Đã xong | 2,0 | [alb-dualstack-active.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/alb-dualstack-active.jpg), [tg-targets-healthy.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/tg-targets-healthy.jpg) |
| 17/12 | Tạo Route 53 Private Hosted Zone `dualstack.internal` với 6 bản ghi `AAAA`/`A` (gồm Alias ALB) và chạy kiểm thử `dig`, `curl -4/-6`, `ping -6`, EIGW outbound. | Đã xong | 1,5 | [route53-private-zone-aaaa.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/route53-private-zone-aaaa.jpg), [test-alb-route53-ipv6.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-alb-route53-ipv6.jpg), [test-eigw-private-ec2.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-eigw-private-ec2.jpg) |
| 17/12 | Lưu script kiểm thử, ảnh minh chứng (đã che thông tin khóa riêng tư), cập nhật GitHub, viết báo cáo Tuần 2 và dừng EC2 sau phiên làm việc. | Đã xong | 1,0 | [ipv6_connectivity_tests.sh](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/scripts/ipv6_connectivity_tests.sh), [Lịch sử commit](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main) |

**Tổng thời lượng: 8,5 giờ.**

## 4. KẾ HOẠCH DỰ KIẾN TUẦN 3
Từ 19/12 đến 25/12/2026. Mục tiêu là tích hợp bảo mật, giám sát (CloudWatch, VPC Flow Logs) và tự động hóa hạ tầng bằng IaC (CloudFormation).

| Công việc dự kiến | Số giờ dự kiến |
|---|---|
| Rà soát và siết chặt bảo mật (thu hẹp nguồn SSH trên `Bastion-SG`, kiểm tra NACL và xác minh chặn kết nối inbound IPv6 từ Internet vào Private EC2 qua EIGW). | 1,5 |
| Bật VPC Flow Logs đẩy về CloudWatch Logs (ghi nhận lưu lượng IPv4/IPv6 thực tế) và tạo CloudWatch Alarm / Dashboard cho ALB và EC2. | 2,5 |
| Xây dựng tệp CloudFormation template (`iac/dualstack-vpc.yaml`) tái tạo toàn bộ kiến trúc Dual-Stack VPC, Subnets, IGW, EIGW, Security Groups, EC2, ALB và Route 53; kiểm thử validate/deploy stack. | 3,5 |
| Chụp ảnh minh chứng Tuần 3, dọn dẹp tài nguyên sau phiên làm việc, commit GitHub và nộp BC Tuần 3. | 1,0 |
| **Tổng** | **8,5** |

## 5. KHAI BÁO SỬ DỤNG TRÍ TUỆ NHÂN TẠO
- **Công cụ và mô hình sử dụng:** Sinh viên sử dụng Antigravity (Gemini 4).
- **Phạm vi sử dụng AI:**
  1. Hỗ trợ tham khảo cấu hình Security Groups Dual-Stack, xử lý lỗi bật Primary IPv6 cho Target Group IPv6 và gợi ý đoạn User Data web server Python Dual-Stack cùng script kiểm thử `scripts/ipv6_connectivity_tests.sh`.
  2. Hỗ trợ rà soát thông số cấu hình và kiểm tra tính nhất quán giữa minh chứng ảnh chụp với báo cáo Tuần 2.
- **Phần việc và trách nhiệm của sinh viên:**
  - **Đoàn Thanh Liêm:** Trực tiếp thao tác tạo 3 Security Groups, 3 EC2 có IPv6, bật Primary IPv6, tạo IPv6 Target Group, Dual-Stack ALB và Route 53 Private Hosted Zone (`dualstack.internal`) trên AWS Learner Lab (`us-east-1`), trực tiếp kết nối Session Manager/SSH chạy các lệnh kiểm thử `dig`, `curl -4/-6`, `ping -6`, EIGW outbound, chụp toàn bộ ảnh minh chứng và nắm vững từng thông số cấu hình để giải trình khi vấn đáp.
