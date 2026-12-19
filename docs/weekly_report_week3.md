# BÁO CÁO TIẾN ĐỘ TUẦN 3

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Môn học:** Cloud Computing, Đợt 2, HK1 2026-2027
- **Mã môn học:** 261CLCO332779_04
- **Giảng viên hướng dẫn:** Huỳnh Xuân Phụng
- **Khung thời gian Tuần 3:** 19/12/2026 – 25/12/2026

| Họ và tên | MSSV | Vai trò |
|---|---|---|
| Đoàn Thanh Liêm | 24110270 | Bổ sung minh chứng định tuyến Private-RT, siết chặt bảo mật Bastion-SG/NACL, bật VPC Flow Logs về S3, tạo CloudWatch Alarm & Dashboard, viết và kiểm chứng IaC CloudFormation (`iac/dualstack-vpc.yaml`), tách commit theo hạng mục và viết báo cáo |

## 1. LINK GITHUB VÀ DANH SÁCH COMMIT TÁCH THEO HẠNG MỤC
- Repository: https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc
- Tệp IaC CloudFormation: [iac/dualstack-vpc.yaml](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/iac/dualstack-vpc.yaml)
- Các commit Tuần 3 (đã tách riêng theo từng hạng mục theo yêu cầu GVHD):
  1. **Hạng mục 1 (Định tuyến Private-RT & Bảo mật):** [Commit `2779423`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/2779423)
  2. **Hạng mục 2 (VPC Flow Logs S3, CloudWatch Alarm & Dashboard):** [Commit `39f2124`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/39f2124)
  3. **Hạng mục 3 (IaC CloudFormation `iac/dualstack-vpc.yaml` & kiểm chứng):** [Commit `e2b0e4a`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/e2b0e4a)
  4. **Lịch sử commit đầy đủ:** [Commits main](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main)

## 2. MINH CHỨNG CÔNG VIỆC TUẦN 3 (`us-east-1`, Account `0373-3194-4818`)

### 2.1. Minh chứng định tuyến Private-RT & Siết chặt bảo mật ([Commit `2779423`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/2779423))
1. **Định tuyến Private Subnet (`Private-RT` / `rtb-0171b4ef8bb8b2916`):** Xác nhận trực tiếp trên AWS Console có đủ 3 tuyến đường đang `Active` gắn với 2 Private Subnets (`Private-Subnet-1a`, `Private-Subnet-2b`):
   - `::/0` → `eigw-0bc238a10c2ff0ad2` (IPv6 outbound-only qua Egress-Only IGW, không có tuyến `0.0.0.0/0`).
   - `2600:1f18:7516:ec00::/56` → `local` và `10.0.0.0/16` → `local`.
   - Minh chứng: [private-rt-eigw-route.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/private-rt-eigw-route.jpg).
2. **Thu hẹp nguồn SSH trên `Bastion-SG` (`sg-0b7a0d771666b517c`):** Đã thu hẹp luật Inbound SSH (TCP 22) từ `0.0.0.0/0` xuống đúng địa chỉ IP cá nhân `171.250.163.203/32` nhằm giảm bề mặt tấn công; đồng thời vẫn có thể truy cập quản trị qua SSM Session Manager (`LabRole`) mà không cần mở rộng cổng SSH.
   - Minh chứng: [bastion-sg-ssh-restricted.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/bastion-sg-ssh-restricted.jpg).
3. **Kiểm tra Network ACL (`acl-0293ee17bc3ce59a7`, 4 Subnets của `DualStack-VPC`):** Xác nhận NACL cho phép cả IPv4 (Rule `100`, `0.0.0.0/0`) và IPv6 (Rule `101`, `::/0`) để lớp Security Groups stateful kiểm soát chi tiết theo từng tầng và EIGW chặn toàn bộ kết nối inbound IPv6 khởi tạo từ Internet vào Private Subnets.
   - Minh chứng: [vpc-nacl-dualstack.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-nacl-dualstack.jpg).

### 2.2. Giám sát: VPC Flow Logs, CloudWatch Alarm & Dashboard ([Commit `39f2124`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/39f2124))
1. **VPC Flow Logs & xử lý giới hạn `LabRole` trên AWS Learner Lab:**
   - Khi cấu hình VPC Flow Logs đẩy trực tiếp vào CloudWatch Log Group (`/aws/vpc/dualstack-flow-logs`) bằng `LabRole`, AWS ghi nhận `Deliver logs status: Access error` do Trust Policy của `LabRole` trên Learner Lab không cấp quyền cho dịch vụ `vpc-flow-logs.amazonaws.com` (và quy định không cho tạo IAM role mới).
   - **Cách khắc phục tuân thủ ràng buộc Learner Lab:** Tạo S3 Bucket `dualstack-vpc-flowlogs-24110270` (gắn tag `Project`/`Owner`, chặn public access) và cấu hình VPC Flow Logs (`fl-02c53f77e0e2d02d4`, Filter `All`, chu kỳ `1 minute`) đẩy về S3 Bucket (không cần IAM Role). Kết quả: `Deliver logs status: Active`, đã sinh 7 tệp `.log.gz` thực tế.
   - **Phân tích mẫu log thực tế ([vpc-flowlogs-sample.log](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-sample.log)):** Trong tệp log tải từ S3 có **112 dòng IPv6** và **141 dòng IPv4**, ghi nhận rõ lưu lượng IPv6 trực tiếp từ máy khách Việt Nam (`2402:800:62a7:92cf:a5f6:a613:9ce9:fe3d`) tới Dual-Stack ALB (`2600:1f18:7516:ec01:ed1f:e4b9:b310:c78f`, cổng 80 → `ACCEPT OK`) và từ ALB tới 2 backend IPv6 `Web-EC2-1a` (`ec02:...`), `Web-EC2-2b` (`ec03:...`); đồng thời ghi nhận các lượt quét cổng lạ IPv4 từ Internet (cổng `48701`, `5060`, `2375`...) bị chặn (`REJECT OK`).
   - Minh chứng: [vpc-flowlogs-s3-active.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-s3-active.jpg), [s3-flowlogs-objects.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/s3-flowlogs-objects.jpg), [vpc-flowlogs-sample.log](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-sample.log).
2. **CloudWatch Alarm & Dashboard:**
   - Tạo Alarm `DualStack-ALB-UnHealthyHost-Alarm` theo dõi metric `UnHealthyHostCount >= 1` (chu kỳ 1 phút) cho `DualStack-Web-TG`, trạng thái hiện tại **`OK`**.
   - Tạo Dashboard `DualStack-VPC-Dashboard` hiển thị trực quan biểu đồ `RequestCount` của `DualStack-ALB` và `CPUUtilization` của `Web-EC2-1a` (`i-0bb952beb3228374e`) và `Web-EC2-2b` (`i-0bda0b03c4984dc85`).
   - Minh chứng: [cloudwatch-alarm-ok.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cloudwatch-alarm-ok.jpg), [cloudwatch-dashboard.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cloudwatch-dashboard.jpg).

### 2.3. Tự động hóa hạ tầng bằng IaC CloudFormation ([Commit `e2b0e4a`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/e2b0e4a))
- Xây dựng tệp [iac/dualstack-vpc.yaml](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/iac/dualstack-vpc.yaml) mô tả đầy đủ kiến trúc Dual-Stack VPC gồm **9 Parameters**, **28 Resources** (VPC Dual-Stack + cấp động 4 subnet `/64` từ dải `/56` bằng hàm `!Cidr`, IGW, EIGW, Route Tables, 3 Security Groups với `AllowedSshCidr`, 2 EC2 `t3.micro` bật `EnablePrimaryIpv6: true` + `LabInstanceProfile` + User Data web Dual-Stack, IPv6 Target Group, Dual-Stack ALB, Route 53 Private Hosted Zone `A/AAAA` Alias, S3 Flow Logs Bucket + VPC Flow Log và CloudWatch Alarm) và **5 Outputs**.
- Kiểm chứng trực tiếp trên AWS CloudFormation Console (`DualStack-VPC-IaC-Check`, `us-east-1`): template vượt qua kiểm tra cú pháp & schema, hiển thị đầy đủ 9 Parameters ở bước `Review and create` mà không phát sinh lỗi; sẵn sàng tái sử dụng cho Phase 2–3.
- Minh chứng: [iac/dualstack-vpc.yaml](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/iac/dualstack-vpc.yaml), [cfn-template-validated.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cfn-template-validated.jpg).

## 3. BÁO CÁO TIẾN ĐỘ TUẦN 3

| Mốc thời gian | Công việc / dịch vụ AWS | Hoàn thành | Giờ ước tính | Minh chứng & Commit cụ thể |
|---|---|---|---|---|
| 19/12 | Chụp minh chứng `Private-RT` (`::/0` → `eigw-0bc238a10c2ff0ad2`), thu hẹp nguồn SSH `Bastion-SG` về `/32` và kiểm tra NACL hỗ trợ IPv4/IPv6. | Đã xong | 1,5 | [Commit `2779423`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/2779423) ([Private-RT](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/private-rt-eigw-route.jpg), [Bastion-SG](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/bastion-sg-ssh-restricted.jpg), [NACL](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-nacl-dualstack.jpg)) |
| 19/12 | Bật VPC Flow Logs (xử lý lỗi `Access error` của `LabRole` sang S3 Bucket `dualstack-vpc-flowlogs-24110270`), phân tích log IPv4/IPv6 thực tế và tạo CloudWatch Alarm + Dashboard. | Đã xong | 2,5 | [Commit `39f2124`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/39f2124) ([FlowLogs Active](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-s3-active.jpg), [S3 Logs](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/s3-flowlogs-objects.jpg), [Sample Log](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/vpc-flowlogs-sample.log), [Alarm](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cloudwatch-alarm-ok.jpg), [Dashboard](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cloudwatch-dashboard.jpg)) |
| 19/12 | Xây dựng tệp CloudFormation `iac/dualstack-vpc.yaml` (28 tài nguyên, tái sử dụng cho Phase 2–3) và kiểm chứng hợp lệ trên AWS CloudFormation Console. | Đã xong | 3,5 | [Commit `e2b0e4a`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/e2b0e4a) ([dualstack-vpc.yaml](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/iac/dualstack-vpc.yaml), [CFN Validated](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week3/cfn-template-validated.jpg)) |
| 19/12 | Tổng hợp báo cáo tiến độ Tuần 3, kiểm tra công khai toàn bộ link commit/minh chứng và dừng tài nguyên sau phiên làm việc. | Đã xong | 1,0 | [weekly_report_week3.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/weekly_report_week3.md) |

**Tổng thời lượng: 8,5 giờ.**

## 4. KẾ HOẠCH DỰ KIẾN TUẦN 4
Từ 26/12/2026 đến 01/01/2027. Mục tiêu là kiểm thử tổng thể, tối ưu chi phí, dọn dẹp tài nguyên, báo cáo chi phí cuối đợt, hoàn thiện báo cáo tổng kết và quay video demo (≤ 10 phút).

| Công việc dự kiến | Số giờ dự kiến |
|---|---|
| Kiểm thử tổng thể lại toàn bộ hệ thống (Dual-Stack ALB IPv4/IPv6, EIGW outbound, Route 53 AAAA, CloudWatch & Flow Logs) và quay video demo ≤ 10 phút. | 2,5 |
| Phân tích chi phí thực tế trên AWS Learner Lab, so sánh chi phí Public IPv4 theo giờ vs IPv6/EIGW và đề xuất lộ trình mở rộng Phase 2 (DNS64/NAT64) & Phase 3. | 2,0 |
| Hoàn thiện tài liệu so sánh IPv4/IPv6 trên AWS và báo cáo tổng kết cuối kỳ (`docs/final_report.md`, `docs/weekly_report_week4.md`). | 2,5 |
| Dọn dẹp toàn bộ tài nguyên tính phí theo giờ (EC2, ALB, Route 53, S3 Flow Logs), chụp minh chứng chi phí cuối đợt và commit tách theo hạng mục lên GitHub. | 1,5 |
| **Tổng** | **8,5** |

## 5. KHAI BÁO SỬ DỤNG TRÍ TUỆ NHÂN TẠO
- **Công cụ và mô hình sử dụng:** Sinh viên sử dụng Antigravity (Gemini 4).
- **Phạm vi sử dụng AI:**
  1. Hỗ trợ phân tích nguyên nhân lỗi `Access error` của `LabRole` khi đẩy VPC Flow Logs vào CloudWatch Logs trên Learner Lab và đề xuất phương án chuyển sang S3 Bucket không cần IAM Role.
  2. Hỗ trợ soạn khung cấu trúc CloudFormation template `iac/dualstack-vpc.yaml` (cách dùng `!Cidr` chia 4 subnet `/64` động và cờ `EnablePrimaryIpv6`), lọc mẫu log IPv4/IPv6 từ tệp `.log.gz` và rà soát tính nhất quán của báo cáo.
- **Phần việc và trách nhiệm của sinh viên:**
  - **Đoàn Thanh Liêm:** Trực tiếp thao tác trên AWS Learner Lab (`us-east-1`) chụp minh chứng `Private-RT`, thu hẹp SSH trên `Bastion-SG`, kiểm tra NACL, tạo S3 Bucket `dualstack-vpc-flowlogs-24110270`, bật VPC Flow Logs về S3, tạo lưu lượng kiểm thử, tải tệp `.log.gz`, tạo CloudWatch Alarm & Dashboard, kiểm chứng template `iac/dualstack-vpc.yaml` trên AWS CloudFormation Console và nắm vững từng thành phần để giải trình khi vấn đáp.
