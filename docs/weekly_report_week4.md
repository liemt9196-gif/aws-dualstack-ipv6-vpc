# BÁO CÁO TIẾN ĐỘ TUẦN 4

- **Đề tài:** Designing a Dual-Stack IPv4/IPv6 VPC (Group: Networking & Compute)
- **Môn học:** Cloud Computing, Đợt 2, HK1 2026-2027
- **Mã môn học:** 261CLCO332779_04
- **Giảng viên hướng dẫn:** Huỳnh Xuân Phụng
- **Khung thời gian Tuần 4:** 26/12/2026 – 01/01/2027

| Họ và tên | MSSV | Vai trò |
|---|---|---|
| Đoàn Thanh Liêm | 24110270 | Kiểm thử tổng thể hệ thống, cập nhật README (Deploy/Clean up), quay Video Demo ≤ 10 phút, đối chiếu chi phí (`$12.5/$50`), dọn dẹp sạch tài nguyên AWS, hoàn thiện Báo cáo tổng kết cuối kỳ (kèm Appendix A/B) và Báo cáo Tuần 4 |

## 1. LINK GITHUB, GOOGLE DRIVE VÀ DANH SÁCH COMMIT TÁCH THEO HẠNG MỤC
- Repository: https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc
- Báo cáo tổng kết cuối kỳ (Markdown): [docs/final_report.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/final_report.md)
- **Google Drive – Thư mục gói nộp (`P699_24110270`):** https://drive.google.com/drive/folders/1qWmesmhPkwJ3y_0tln9aNLr-qxtFmwxW
- **Google Drive – Báo cáo tổng kết cuối kỳ (PDF):** https://drive.google.com/file/d/1_QheIzk4D2OI3Isi2aymgq02CCCEclKJ/view
- **Google Drive – Video Demo live (`06:44`):** https://drive.google.com/file/d/1TyW7ahwJF-BUvgQl8cpGy0_iWye1ieA9/view
- **Google Drive – Gói nén `P699_24110270.zip`:** https://drive.google.com/file/d/1At8NzWhKlRphYFL8oknoNe124F_HTE1r/view
- Các commit Tuần 4 (tách riêng theo từng hạng mục):
  1. **Hạng mục 1 (README Deploy/Clean up & Kiểm thử tổng thể cuối đợt):** [Commit `fde1c61`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/fde1c61)
  2. **Hạng mục 2 (Báo cáo chi phí & Dọn dẹp tài nguyên AWS):** [Commit `557a63c`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/557a63c)
  3. **Hạng mục 3 (Báo cáo tổng kết cuối kỳ & Phụ lục A/B):** [Commit `a618345`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/a618345)
  4. **Lịch sử commit đầy đủ:** [Commits main](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commits/main)

## 2. MINH CHỨNG CÔNG VIỆC TUẦN 4 (`us-east-1`, Account `0373-3194-4818`)

### 2.1. Kiểm thử tổng thể & Cập nhật README ([Commit `fde1c61`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/fde1c61))
- Bổ sung hướng dẫn **Deploy** (bằng CloudFormation `iac/dualstack-vpc.yaml`) và **Clean up** chi tiết trong [README.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/README.md).
- Chạy kiểm thử tổng thể cuối đợt qua SSM Session Manager trên `Bastion-Test-1a` (`31/12/2026`): `dig +short AAAA` trả về đủ 4 IPv6 (`web1`, `web2`, 2 nút `app`), `curl -4` và `curl -6` qua Dual-Stack ALB đều thành công (`X-Forwarded` ghi nhận đúng `52.206.220.67` và `2600:1f18:7516:ec00:5210:425f:a9bd:ca4a`), `ping -6` đạt `2/2` gói (`0% loss`, avg `0.733 ms`).
- Quay **Video Demo** hệ thống chạy live trên AWS: thời lượng **`06:44`** (`≤ 10 phút` theo Rubric), dung lượng sau nén `14.1 MB` (`Demo_DualStack_IPv6_VPC_24110270.mp4`).
- Minh chứng: [final-e2e-test.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/final-e2e-test.jpg), [README.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/README.md).

### 2.2. Báo cáo chi phí & Dọn dẹp toàn bộ tài nguyên ([Commit `557a63c`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/557a63c))
- **Chi phí cuối đợt:** Tài khoản AWS Learner Lab sử dụng hết **`$12.5 / $50`** (tiết kiệm 75% ngân sách nhờ dùng Egress-Only IGW `$0` thay NAT Gateway, không gán Public IPv4 cho Private EC2 và Stop EC2 sau mỗi buổi). Trên Cost Explorer tháng `12/2026` hiển thị `Service count: 12` và `Total cost: -$0.00` do khấu trừ Credit của tài khoản Lab.
- **Dọn dẹp tài nguyên:** Đã `Terminate` toàn bộ 3 EC2 (`Web-EC2-1a`, `Web-EC2-2b`, `Bastion-Test-1a`), xóa `DualStack-ALB` (`0` load balancers), xóa `DualStack-Web-TG`, xóa VPC Flow Logs + S3 Bucket và xóa các bản ghi/Hosted Zone Route 53 (`0` hosted zones).
- Minh chứng: [learner-lab-cost.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/learner-lab-cost.jpg), [cost-explorer-dec2026.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cost-explorer-dec2026.jpg), [cleanup-ec2-terminated.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-ec2-terminated.jpg), [cleanup-alb-deleted.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-alb-deleted.jpg), [cleanup-route53-deleted.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-route53-deleted.jpg).

### 2.3. Báo cáo tổng kết cuối kỳ & Phụ lục A/B ([Commit `a618345`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/a618345))
- Hoàn thiện [docs/final_report.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/final_report.md) (kèm bản Word & PDF) đầy đủ **9 mục** theo Student Guide & Evaluation Rubric cùng **Appendix A (Worklog 4 tuần, 34,0 giờ)** và **Appendix B (AI Usage Declaration)**.

## 3. BÁO CÁO TIẾN ĐỘ TUẦN 4

| Mốc thời gian | Công việc / dịch vụ AWS | Hoàn thành | Giờ ước tính | Minh chứng & Commit cụ thể |
|---|---|---|---|---|
| 31/12 | Cập nhật `README.md` (Deploy & Clean up), kiểm thử tổng thể cuối đợt (`dig`, `curl -4/-6`, `ping -6`). | Đã xong | 2,0 | [Commit `fde1c61`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/fde1c61) ([README.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/README.md), [final-e2e-test.jpg](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/final-e2e-test.jpg)) |
| 01/01 | Quay Video Demo live trên AWS (`06:44`), nén video (`14.1 MB`). | Đã xong | 2,0 | `Demo_DualStack_IPv6_VPC_24110270.mp4` |
| 01/01 | Đối chiếu chi phí (`$12.5/$50`, Cost Explorer) và dọn dẹp sạch EC2, ALB, Target Group, Flow Logs/S3, Route 53. | Đã xong | 1,5 | [Commit `557a63c`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/557a63c) ([Chi phí](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/learner-lab-cost.jpg), [EC2 Terminated](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-ec2-terminated.jpg), [ALB 0](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-alb-deleted.jpg), [Route53 0](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/evidence/week4/cleanup-route53-deleted.jpg)) |
| 01/01 | Viết Báo cáo tổng kết cuối kỳ (`docs/final_report.md`, DOCX/PDF kèm Appendix A/B) và Báo cáo Tuần 4. | Đã xong | 3,0 | [Commit `a618345`](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/commit/a618345) ([final_report.md](https://github.com/liemt9196-gif/aws-dualstack-ipv6-vpc/blob/main/docs/final_report.md)) |

**Tổng thời lượng Tuần 4: 8,5 giờ.** *(Tổng cộng cả 4 tuần: 34,0 giờ.)*

## 4. KHAI BÁO SỬ DỤNG TRÍ TUỆ NHÂN TẠO
- **Công cụ và mô hình sử dụng:** Sinh viên sử dụng Antigravity (Gemini 4).
- **Phạm vi sử dụng AI:**
  1. Hỗ trợ lên kịch bản quay Video Demo (≤ 10 phút), nén video bằng `ffmpeg` (`846.8 MB → 14.1 MB`), rà soát gói nộp cuối kỳ theo *Student Guide & Evaluation Rubric*.
  2. Hỗ trợ biên tập cấu trúc `docs/final_report.md` (9 mục + Appendix A/B), `README.md` (hướng dẫn Deploy/Clean up) và Báo cáo Tuần 4.
- **Phần việc và trách nhiệm của sinh viên:**
  - **Đoàn Thanh Liêm:** Trực tiếp khởi chạy lại hệ thống, chạy kiểm thử tổng thể cuối đợt, tự thuyết minh và quay Video Demo live trên AWS (`06:44`), tự kiểm tra chi phí (`$12.5/$50`), tự tay dọn dẹp sạch toàn bộ tài nguyên trên AWS Learner Lab (`us-east-1`), chụp ảnh minh chứng và sẵn sàng giải trình mọi phần khi vấn đáp.
