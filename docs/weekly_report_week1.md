# Báo cáo Tuần 1 (04/12/2026 – 11/12/2026)

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Sinh viên thực hiện:** `24110270` (Trưởng nhóm)
- **Tổng thời gian làm việc Tuần 1:** 8.5 giờ

## 1. Công việc đã hoàn thành trong Tuần 1
1. **Nghiên cứu dịch vụ và lý thuyết IPv6 trên AWS (2.5 giờ):**
   - Tìm hiểu cách cấp phát dải IPv6 `/56` cho VPC và chia `/64` cho từng subnet.
   - Phân biệt cơ chế **Internet Gateway (IGW)** và **Egress-Only Internet Gateway (EIGW)** cho Private Subnet.
   - Tìm hiểu Dual-Stack ALB, bản ghi `AAAA` trong Route 53 Private Hosted Zone, và tổng hợp bảng so sánh IPv4/IPv6 cùng các dịch vụ AWS chưa hỗ trợ đầy đủ IPv6 (`docs/week1_services_and_ipv6_comparison.md`).
2. **Thiết kế kiến trúc & Vẽ sơ đồ (2.0 giờ):**
   - Quy hoạch dải mạng Dual-Stack qua 2 Availability Zones (`us-east-1a`, `us-east-1b`) gồm 2 Public Subnets và 2 Private Subnets.
   - Hoàn thiện sơ đồ kiến trúc hệ thống (`diagrams/architecture.png`).
3. **Triển khai nền tảng trên AWS Learner Lab – Region `us-east-1` (Account `0373-3194-4818`) (3.0 giờ):**
   - Kiểm tra sẵn sàng `LabRole` / `LabInstanceProfile` (không tạo IAM user/role mới).
   - Tạo `DualStack-VPC` (`vpc-02fa60c2df4cb1edb`) với IPv4 `10.0.0.0/16` và Amazon-provided IPv6 `2600:1f18:7516:ec00::/56`; bật *DNS hostnames* và *DNS resolution*.
   - Tạo 4 Subnets:
     - `Public-Subnet-1a` (`us-east-1a`): `10.0.1.0/24` | `2600:1f18:7516:ec00::/64`
     - `Public-Subnet-2b` (`us-east-1b`): `10.0.2.0/24` | `2600:1f18:7516:ec01::/64`
     - `Private-Subnet-1a` (`us-east-1a`): `10.0.11.0/24` | `2600:1f18:7516:ec02::/64`
     - `Private-Subnet-2b` (`us-east-1b`): `10.0.12.0/24` | `2600:1f18:7516:ec03::/64`
   - Tạo và gắn `DualStack-IGW` và `DualStack-EIGW` (`eigw-0bc238a10c2ff0ad2`) vào VPC.
   - Cấu hình `Public-RT` (`0.0.0.0/0` & `::/0` → IGW) và `Private-RT` (`::/0` → EIGW).
   - Gắn đầy đủ tag `Project=DualStack-IPv6-VPC` và `Owner=24110270` cho toàn bộ tài nguyên; lưu ảnh minh chứng `Resource map` và `EIGW`.
4. **Khởi tạo Git & Lưu trữ minh chứng (1.0 giờ):**
   - Khởi tạo repository GitHub (`aws-dualstack-ipv6-vpc`) chứa sơ đồ, tài liệu nghiên cứu và ảnh chụp minh chứng Tuần 1.

## 2. Phần có sử dụng AI hỗ trợ
- Sử dụng AI hỗ trợ tạo file sơ đồ kiến trúc SVG/PNG (`diagrams/architecture.svg`), hệ thống hóa bảng so sánh IPv4/IPv6 (`docs/week1_services_and_ipv6_comparison.md`) và rà soát các bước cấu hình VPC trên AWS Console. Toàn bộ tài nguyên VPC, Subnets, IGW, EIGW và Route Tables đều được tự tay triển khai và kiểm tra trực tiếp trên AWS Academy Learner Lab.

## 3. Kế hoạch Tuần 2 (12/12/2026 – 18/12/2026)
- Cấu hình Security Groups hỗ trợ cả IPv4 (`0.0.0.0/0`) và IPv6 (`::/0`).
- Triển khai EC2 (`t3.micro`, gắn `LabInstanceProfile`) có địa chỉ IPv6 và kiểm thử outbound IPv6 qua EIGW.
- Triển khai Dual-Stack ALB, Route 53 Private Hosted Zone (bản ghi `AAAA` & `A`) và thực hiện các bài kiểm thử kết nối IPv6.
