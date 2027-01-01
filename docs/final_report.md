# BÁO CÁO TỔNG KẾT ĐỒ ÁN: DESIGNING A DUAL-STACK IPv4/IPv6 VPC

| Mục | Thông tin |
|---|---|
| **Môn học / Lớp** | Cloud Computing (Đợt 2 – HK1 2026–2027) / `261CLCO332779_04` |
| **Đề tài** | Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute) |
| **Sinh viên thực hiện** | Đoàn Thanh Liêm – MSSV: `24110270` |
| **Giảng viên hướng dẫn** | TS. Huỳnh Xuân Phụng |
| **Thời gian thực hiện** | 05/12/2026 – 01/01/2027 (4 tuần, tổng 34,0 giờ) |
| **Môi trường triển khai** | AWS Academy Learner Lab (`Account ID: 0373-3194-4818`, Region `us-east-1`) |
| **Repository GitHub** | https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc |

---

## 1. Giới thiệu (Introduction)

### 1.1. Bối cảnh và bài toán
Sự bùng nổ của các dịch vụ đám mây, ứng dụng di động và thiết bị IoT đã làm cạn kiệt nguồn địa chỉ IPv4 công cộng. Từ tháng 02/2024, AWS áp dụng chính sách tính phí theo giờ đối với mọi địa chỉ Public IPv4 (`$0.005/giờ` mỗi IP, tương đương `~$3.60/tháng` cho mỗi IP đang sử dụng hoặc nhàn rỗi). Trong bối cảnh đó, việc xây dựng hạ tầng mạng hỗ trợ song song IPv4 và IPv6 (**Dual-Stack**) giúp hệ thống vừa phục vụ được khách hàng IPv6 hiện đại, vừa duy trì tương thích ngược với hạ tầng IPv4 truyền thống, đồng thời đặt nền móng cho lộ trình loại bỏ dần chi phí Public IPv4 và NAT Gateway.

### 1.2. Mục tiêu và phạm vi đồ án (Phase 1)
Đồ án thực hiện **Phase 1** trong 4 tuần trên AWS Academy Learner Lab với các sản phẩm bắt buộc:
1. **Dual-Stack VPC:** Cấp phát dải IPv4 CIDR `10.0.0.0/16` và Amazon-provided IPv6 CIDR `/56` (`2600:1f18:7516:ec00::/56`), chia 4 subnet (`/24` IPv4 và `/64` IPv6) qua 2 Availability Zones (`us-east-1a`, `us-east-1b`).
2. **EC2 với địa chỉ IPv6:** Triển khai các EC2 `t3.micro` trong Private Subnets có địa chỉ IPv6 `/128`, không gán Public IPv4, gắn `LabInstanceProfile` (`LabRole`).
3. **Dual-Stack Application Load Balancer (ALB):** Đặt tại 2 Public Subnets, tiếp nhận lưu lượng từ Internet bằng cả IPv4 và IPv6, chuyển tiếp qua IPv6 Target Group tới các EC2 backend.
4. **Egress-Only Internet Gateway (EIGW):** Định tuyến `::/0` cho Private Subnets nhằm cho phép outbound IPv6 một chiều ra Internet và chặn toàn bộ kết nối inbound IPv6 khởi tạo từ bên ngoài.
5. **Amazon Route 53 Private Hosted Zone:** Tạo zone `dualstack.internal` gắn với VPC, cấu hình đầy đủ bản ghi `AAAA` (IPv6) và `A` (IPv4).
6. **Kiểm thử, Giám sát, IaC và So sánh IPv4/IPv6:** Kiểm chứng kết nối thực tế (`dig AAAA`, `curl -4/-6`, `ping -6`, EIGW outbound), bật VPC Flow Logs + CloudWatch Alarm/Dashboard, viết CloudFormation template `iac/dualstack-vpc.yaml`, tổng hợp danh sách dịch vụ AWS chưa hỗ trợ IPv6 và định hướng Phase 2–3.

---

## 2. Kiến trúc hệ thống (Architecture & Design)

### 2.1. Sơ đồ kiến trúc
Sơ đồ kiến trúc tổng thể được lưu tại [diagrams/architecture.drawio](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.drawio) và [diagrams/architecture.png](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/diagrams/architecture.png).

### 2.2. Quy hoạch địa chỉ IPv4 / IPv6 và định tuyến
| Thành phần | Availability Zone | IPv4 CIDR | IPv6 CIDR | Route Table | Gateway đích |
|---|---|---|---|---|---|
| `DualStack-VPC` (`vpc-02fa60c2df4cb1edb`) | `us-east-1` | `10.0.0.0/16` | `2600:1f18:7516:ec00::/56` | — | — |
| `Public-Subnet-1a` | `us-east-1a` | `10.0.1.0/24` | `2600:1f18:7516:ec00::/64` | `Public-RT` | `IGW` (`0.0.0.0/0` & `::/0`) |
| `Public-Subnet-2b` | `us-east-1b` | `10.0.2.0/24` | `2600:1f18:7516:ec01::/64` | `Public-RT` | `IGW` (`0.0.0.0/0` & `::/0`) |
| `Private-Subnet-1a` | `us-east-1a` | `10.0.11.0/24` | `2600:1f18:7516:ec02::/64` | `Private-RT` | `EIGW` (`::/0` only) |
| `Private-Subnet-2b` | `us-east-1b` | `10.0.12.0/24` | `2600:1f18:7516:ec03::/64` | `Private-RT` | `EIGW` (`::/0` only) |

### 2.3. Lý do lựa chọn dịch vụ và tuân thủ giới hạn Learner Lab
- **Region `us-east-1`:** Tuân thủ giới hạn chỉ dùng `us-east-1`/`us-west-2` và hỗ trợ đầy đủ Dual-Stack ALB, EIGW, IPv6 Target Group.
- **IAM (`LabRole` / `LabInstanceProfile`):** Không tạo IAM user/role mới; gắn `LabInstanceProfile` cho EC2 để dùng SSM Session Manager thay thế cho việc mở rộng cổng SSH.
- **Compute (`t3.micro`, EBS `8 GiB gp3`):** Nằm trong giới hạn `nano`–`large`, tối đa 9 EC2/32 vCPU, EBS ≤ 100 GB.
- **Không dùng NAT Gateway cho Private Subnet:** Tiết kiệm `~$0.045/giờ` (`~$32.4/tháng`) và phù hợp định hướng chuyển dịch sang IPv6 của Phase 2–3.
- **So sánh IPv4/IPv6 và các dịch vụ chưa hỗ trợ IPv6:** Chi tiết tại [docs/week1_services_and_ipv6_comparison.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/week1_services_and_ipv6_comparison.md) (ghi nhận các dịch vụ/thành phần vẫn phụ thuộc IPv4 hoặc chưa hỗ trợ IPv6 thuần như Amazon WorkSpaces, một số tính năng Amazon AppStream 2.0, AWS Direct Connect Public VIF truyền thống, và nhu cầu NAT64/DNS64 khi kết nối endpoint IPv4-only từ subnet IPv6-only).

---

## 3. Quá trình triển khai (Implementation)

1. **Tuần 1 – Nền tảng mạng:** Tạo `DualStack-VPC` (`vpc-02fa60c2df4cb1edb`), cấp IPv6 `/56`, tạo 4 Subnets `/24` & `/64`, `DualStack-IGW`, `DualStack-EIGW` (`eigw-0bc238a10c2ff0ad2`), cấu hình `Public-RT` và `Private-RT`, kiểm tra `LabRole` và gắn tag `Project=DualStack-IPv6-VPC`, `Owner=24110270`.
2. **Tuần 2 – Tính toán, Cân bằng tải & DNS:**
   - Tạo 3 Security Groups: `ALB-SG` (`sg-0bf10c93b7a76e1c2`), `Bastion-SG` (`sg-0b7a0d771666b517c`), `Web-Private-SG` (`sg-0a52d01154b83c938`).
   - Triển khai `Web-EC2-1a` (`i-0bb952beb3228374e`, `10.0.11.114`, `2600:1f18:7516:ec02:d9a5:27b:db78:a6d8`), `Web-EC2-2b` (`i-0bda0b03c4984dc85`, `10.0.12.32`, `2600:1f18:7516:ec03:8fe9:38dc:9b73:57c7`) và `Bastion-Test-1a` (`i-0a34a8bd3d628a57b`).
   - Cài đặt dịch vụ web Python Dual-Stack (`[::]:80`, `IPV6_V6ONLY=0`) qua User Data.
   - Bật **Primary IPv6** trên ENI, tạo `DualStack-Web-TG` (`IPv6`, 2 target `Healthy`) và `DualStack-ALB` (`Dualstack`, `Active`).
   - Tạo Route 53 Private Hosted Zone `dualstack.internal` với 6 bản ghi `A`/`AAAA` (`web1`, `web2`, `app` Alias).
3. **Tuần 3 – Bảo mật, Giám sát & IaC:**
   - Thu hẹp SSH trên `Bastion-SG` về `171.250.163.203/32`, kiểm tra NACL (`acl-0293ee17bc3ce59a7`) và chụp minh chứng `Private-RT`.
   - Bật VPC Flow Logs (`fl-02c53f77e0e2d02d4`) đẩy về S3 Bucket `dualstack-vpc-flowlogs-24110270`, tạo CloudWatch Alarm `DualStack-ALB-UnHealthyHost-Alarm` (`OK`) và Dashboard `DualStack-VPC-Dashboard`.
   - Viết và kiểm chứng CloudFormation template [iac/dualstack-vpc.yaml](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/iac/dualstack-vpc.yaml) (9 Parameters, 28 Resources, 5 Outputs).
4. **Tuần 4 – Kiểm thử tổng thể, Video Demo, Chi phí & Dọn dẹp:**
   - Cập nhật `README.md` (hướng dẫn Deploy/Clean up), chạy kiểm thử tổng thể cuối đợt, quay Video Demo (`00:06:44`, `14.1 MB`), đối chiếu chi phí (`Used $12.5 of $50`) và xóa sạch tài nguyên tính phí.

---

## 4. Bảo mật và tuân thủ Learner Lab (Security)
- **IAM Least Privilege:** Sử dụng duy nhất `LabRole` / `LabInstanceProfile` cho EC2 và SSM Session Manager; không tạo IAM user/role mới, không lưu cứng Access Key hay khóa `.pem` trong Git (đã bổ sung `.gitignore` chặn `*.pem`).
- **Phân tầng Security Groups:**
  - `ALB-SG` chỉ mở cổng `80` cho `0.0.0.0/0` và `::/0`.
  - `Web-Private-SG` chỉ nhận HTTP `80` từ `ALB-SG`, SSH `22` và `ICMPv6` từ `Bastion-SG`.
  - `Bastion-SG` thu hẹp SSH `22` từ `0.0.0.0/0` xuống `171.250.163.203/32`.
- **Cách ly mạng & EIGW:** Hai máy web nằm ở Private Subnets không có Public IPv4; EIGW chặn 100% kết nối IPv6 chủ động từ Internet vào Private Subnets. Trong [vpc-flowlogs-sample.log](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-sample.log), các lượt quét cổng lạ IPv4 từ Internet (cổng `48701`, `5060`, `2375`...) đều bị chặn với trạng thái `REJECT OK`.

---

## 5. Kiểm thử và Giám sát (Testing & Monitoring)

| Kịch bản kiểm thử | Công cụ / Lệnh | Kết quả đo thực tế | Minh chứng |
|---|---|---|---|
| Phân giải DNS nội bộ `AAAA` / `A` | `dig +short AAAA/A ...dualstack.internal` | Trả về đủ IPv6 & IPv4 của `web1`, `web2`, `app` | [test-alb-route53-ipv6.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-alb-route53-ipv6.jpg) |
| Truy cập Dual-Stack ALB qua IPv4 | `curl -4 -s http://app.dualstack.internal` | Cân bằng tải luân phiên `us-east-1a` ↔ `us-east-1b`, `X-Forwarded: 98.86.232.119` / `52.206.220.67` | [final-e2e-test.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/final-e2e-test.jpg) |
| Truy cập Dual-Stack ALB qua IPv6 | `curl -6 -s http://app.dualstack.internal` | Cân bằng tải luân phiên 2 AZ, `X-Forwarded: 2600:1f18:7516:ec00:5210:425f:a9bd:ca4a` | [final-e2e-test.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/final-e2e-test.jpg) |
| Kiểm thử ICMPv6 nội bộ VPC | `ping -6 -c 2 web1.dualstack.internal` | `2/2` gói thành công, `0% packet loss`, avg `0.607 ms` (Tuần 2) / `0.733 ms` (Tuần 4) | [final-e2e-test.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/final-e2e-test.jpg) |
| Outbound IPv6 từ Private EC2 qua EIGW | `curl -6 https://ipv6.icanhazip.com`, `ping -6 ipv6.google.com` | Trả về đúng `2600:1f18:7516:ec02:d9a5:27b:db78:a6d8`, ping `0% loss` (avg `1.669 ms`); `curl -4` timeout đúng thiết kế | [test-eigw-private-ec2.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week2/test-eigw-private-ec2.jpg) |
| VPC Flow Logs & CloudWatch | S3 Flow Logs, Alarm & Dashboard | `112` dòng IPv6 (`ACCEPT OK` từ IPv6 Việt Nam `2402:800:62a7:...` tới ALB & backend) + `141` dòng IPv4; Alarm `OK` | [vpc-flowlogs-sample.log](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-sample.log) |

---

## 6. Chi phí, Tối ưu hóa và Dọn dẹp (Cost Management & Cleanup)
- **Chi phí thực tế cuối đợt:** **`Used $12.5 of $50`** (tiêu tốn 25% ngân sách Learner Lab sau 4 tuần; xem [learner-lab-cost.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/learner-lab-cost.jpg) và [cost-explorer-dec2026.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cost-explorer-dec2026.jpg)).
- **Các biện pháp tối ưu đã áp dụng:**
  1. Dùng **Egress-Only IGW (`$0`)** thay cho NAT Gateway (`~$32.4/tháng` chưa tính phí xử lý GB).
  2. Dùng **Python Dual-Stack web server** tích hợp sẵn để không phát sinh NAT IPv4 khi cài gói.
  3. Không gán Public IPv4 cho 2 EC2 ở Private Subnet, tránh phí `$0.005/giờ/IP`.
  4. Luôn **Stop EC2** sau mỗi phiên thực hành và **Terminate/Delete** toàn bộ tài nguyên tính phí (`3 EC2`, `DualStack-ALB`, `DualStack-Web-TG`, `Route 53 Hosted Zone`, `S3 Flow Logs`) khi kết thúc Tuần 4.
- **Định hướng Phase 2 & Phase 3:**
  - *Phase 2:* Chuyển Private Subnets sang **IPv6-only** kết hợp **DNS64/NAT64** để vẫn gọi được các dịch vụ bên ngoài IPv4-only.
  - *Phase 3:* Loại bỏ hoàn toàn Public IPv4 trên các tài nguyên không cần thiết để cắt giảm chi phí Public IPv4 theo giờ trên quy mô doanh nghiệp.

---

## 7. Sự cố gặp phải và Bài học kinh nghiệm (Problems Met & Lessons Learned)
1. **Không chọn được EC2 khi tạo Target Group (`Instances` + `IPv6`):**
   - *Nguyên nhân:* Cột `Primary IPv6` trên giao diện Register targets báo `Unassigned` dù EC2 đã có địa chỉ IPv6.
   - *Cách xử lý:* Vào `Actions → Networking → Manage IP addresses` của từng EC2, bật cờ **Primary IPv6** trên `eth0`, đồng thời bổ sung `EnablePrimaryIpv6: true` vào CloudFormation template `iac/dualstack-vpc.yaml`.
2. **VPC Flow Logs báo `Access error` khi đẩy về CloudWatch Logs:**
   - *Nguyên nhân:* Trên Learner Lab, `LabRole` không có Trust Policy cho dịch vụ `vpc-flow-logs.amazonaws.com` và sinh viên không được phép tạo IAM role mới.
   - *Cách xử lý:* Chuyển đích lưu trữ VPC Flow Logs sang **Amazon S3 Bucket** (`dualstack-vpc-flowlogs-24110270`) — không cần IAM role và vẫn thu thập đủ log IPv4/IPv6 thực tế.
3. **Private EC2 không cài được gói qua `dnf` khi không có NAT Gateway:**
   - *Nguyên nhân:* Private Subnet chỉ có tuyến `::/0 → EIGW`, không có tuyến IPv4 `0.0.0.0/0` ra Internet.
   - *Cách xử lý:* Viết ứng dụng web bằng `python3` (`http.server` với `AF_INET6` và `IPV6_V6ONLY=0`) có sẵn trong Amazon Linux 2023 qua User Data.

---

## 8. Đóng góp thành viên, Worklog (Appendix A) & Khai báo AI (Appendix B)

### 8.1. Tổng hợp đóng góp (Team Contribution)
| Sinh viên | MSSV | Trách nhiệm chính | Tổng giờ (4 tuần) |
|---|---|---|---|
| Đoàn Thanh Liêm | `24110270` | Thực hiện toàn bộ thiết kế kiến trúc, vẽ sơ đồ Draw.io, triển khai AWS (VPC, EIGW, SG, EC2 IPv6, Dual-Stack ALB, Route 53 AAAA, S3 Flow Logs, CloudWatch), viết IaC CloudFormation, kiểm thử, quay video demo và viết báo cáo | **34,0 giờ** |

### 8.2. Appendix A – Weekly Worklog (4 tuần)
| Tuần | Khung ngày | Công việc chính | Giờ | Minh chứng / Commit | Sự cố & Cách xử lý |
|---|---|---|---|---|---|
| **Tuần 1** | 05/12 – 11/12 | Thiết kế kiến trúc, vẽ sơ đồ, tạo `DualStack-VPC`, 4 Subnets (`/24` & `/64`), `IGW`, `EIGW`, `Public-RT`, `Private-RT`, kiểm tra `LabRole`, gắn tag. | 8,5 | `evidence/week1/*`, `diagrams/architecture.png`, commit `4d7c17b` | Đồng bộ tên file ảnh `architecture.png` khớp với link báo cáo. |
| **Tuần 2** | 12/12 – 18/12 | Tạo 3 SG Dual-Stack, 3 EC2 có IPv6, IPv6 Target Group, `DualStack-ALB`, Route 53 `dualstack.internal` (`AAAA`/`A`), chạy kiểm thử `dig`, `curl -4/-6`, `ping -6`, EIGW outbound. | 8,5 | `evidence/week2/*`, `scripts/ipv6_connectivity_tests.sh`, commit `a96dab3` | Lỗi `Unassigned` Primary IPv6 → bật cờ Primary IPv6 trên ENI; Private EC2 thiếu IPv4 outbound → dùng Python Dual-Stack có sẵn. |
| **Tuần 3** | 19/12 – 25/12 | Bổ sung ảnh `Private-RT`, thu hẹp SSH `Bastion-SG` (`/32`), kiểm tra NACL, bật VPC Flow Logs về S3, tạo CloudWatch Alarm & Dashboard, viết & kiểm chứng `iac/dualstack-vpc.yaml`. | 8,5 | `evidence/week3/*`, `iac/dualstack-vpc.yaml`, commits `2779423`, `39f2124`, `e2b0e4a`, `a8858e0` | `LabRole` báo `Access error` khi đẩy Flow Logs vào CloudWatch → chuyển sang S3 Bucket không cần IAM Role. |
| **Tuần 4** | 26/12 – 01/01 | Cập nhật `README.md`, kiểm thử tổng thể, quay Video Demo (`06:44`), kiểm tra chi phí (`$12.5/$50`), dọn sạch tài nguyên và viết Báo cáo tổng kết + Tuần 4. | 8,5 | `evidence/week4/*`, `README.md`, `docs/final_report.md`, commits `fde1c61`, `557a63c` | Cost Explorer hiển thị `-$0.00` do khấu trừ Credit Learner Lab → đối chiếu trực tiếp qua Vocareum (`Used $12.5 of $50`). |

### 8.3. Appendix B – AI Usage Declaration
| Phần công việc | Công cụ AI | Nội dung đã hỏi / sử dụng | Cách kiểm tra và điều chỉnh |
|---|---|---|---|
| So sánh IPv4/IPv6 & danh sách dịch vụ chưa hỗ trợ IPv6 | Antigravity (Gemini 4) | Tra cứu đặc tả IPv6 trên VPC, EIGW, ALB, Route 53 và các giới hạn dịch vụ AWS | Đối chiếu lại với AWS Console thực tế tại `us-east-1` và viết lại bằng tiếng Việt theo đúng phạm vi đồ án |
| User Data & script kiểm thử `ipv6_connectivity_tests.sh` | Antigravity (Gemini 4) | Gợi ý web server Python Dual-Stack (`[::]:80`) và các lệnh `dig AAAA`, `curl -4/-6`, `ping -6` | Tự triển khai trên `Web-EC2-1a`/`2b` và chạy trực tiếp qua SSM Session Manager trên `Bastion-Test-1a` |
| Xử lý sự cố `Primary IPv6` & `Flow Logs Access error` | Antigravity (Gemini 4) | Hỏi nguyên nhân không tích được EC2 vào IPv6 Target Group và lỗi `Access error` của `LabRole` | Tự bật Primary IPv6 trên ENI trong EC2 Console và tự tạo S3 Bucket `dualstack-vpc-flowlogs-24110270` kiểm chứng log thực tế |
| CloudFormation `iac/dualstack-vpc.yaml` & rà soát báo cáo | Antigravity (Gemini 4) | Hỗ trợ khung template CloudFormation (`!Cidr` chia 4 subnet `/64` động) và rà soát thông số | Tự tải lên AWS CloudFormation Console (`DualStack-VPC-IaC-Check`) kiểm chứng qua bước Review & giải thích được toàn bộ cấu trúc |

---

## 9. Tài liệu tham khảo (References)
1. AWS Documentation – *IPv6 on AWS VPC & Egress-Only Internet Gateways*: https://docs.aws.amazon.com/vpc/latest/userguide/vpc-ip-addressing.html
2. AWS Documentation – *Dual-Stack Application Load Balancers*: https://docs.aws.amazon.com/elasticloadbalancing/latest/application/application-load-balancers.html
3. AWS Documentation – *Amazon Route 53 Private Hosted Zones & AAAA Records*: https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/hosted-zones-private.html
4. AWS Documentation – *VPC Flow Logs to Amazon S3*: https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs-s3.html
5. AWS Academy Learner Lab – *Student Guide & Evaluation Rubric* (Course `261CLCO332779_04`).
