# Tuần 1: Nghiên cứu dịch vụ AWS và So sánh IPv4 / IPv6

## 1. Các dịch vụ AWS chính sử dụng trong đề tài
- **Amazon VPC (Dual-Stack):** Cho phép cấp phát đồng thời dải địa chỉ IPv4 (`10.0.0.0/16`) và dải địa chỉ IPv6 `/56` do AWS cung cấp (`Amazon-provided IPv6 CIDR block`), sau đó chia thành các subnet `/64` qua nhiều Availability Zones.
- **Internet Gateway (IGW):** Cung cấp kết nối Internet hai chiều cho cả IPv4 (`0.0.0.0/0`) và IPv6 (`::/0`) đối với các Public Subnet.
- **Egress-Only Internet Gateway (EIGW):** Cổng kết nối stateful dành riêng cho **IPv6** ở Private Subnet. EIGW cho phép các máy ảo trong Private Subnet chủ động tạo kết nối đi ra Internet qua IPv6, nhưng chặn các kết nối khởi tạo từ Internet đi vào (vai trò tương tự NAT Gateway ở IPv4 nhưng không cần dịch địa chỉ NAT vì địa chỉ IPv6 là duy nhất toàn cầu).
- **Elastic Load Balancing (Dual-Stack ALB):** Application Load Balancer hỗ trợ kiểu địa chỉ `dualstack`, cho phép tiếp nhận đồng thời lưu lượng IPv4 và IPv6 từ phía người dùng rồi chuyển tiếp tới Target Group.
- **Amazon EC2:** Hỗ trợ gán đồng thời địa chỉ IPv6 từ dải `/64` của subnet cùng với địa chỉ IPv4, chạy trong AWS Learner Lab bằng vai trò `LabInstanceProfile` có sẵn.
- **Amazon Route 53:** Hỗ trợ bản ghi `AAAA` (cho IPv6) và bản ghi `A` (cho IPv4) trong Private Hosted Zone liên kết với VPC.

## 2. So sánh IPv4 và IPv6 trên AWS

| Tiêu chí | IPv4 trên AWS | IPv6 trên AWS |
|---|---|---|
| **Kích thước & định dạng** | 32-bit dạng thập phân (VD: `10.0.0.0/16`) | 128-bit dạng thập lục phân (VD: `2600:1f18:7516:ec00::/56`) |
| **Kích thước CIDR của VPC / Subnet** | VPC từ `/16` đến `/28`; Subnet từ `/16` đến `/28` | VPC cố định `/56` (AWS cấp); Subnet cố định `/64` |
| **Phạm vi địa chỉ** | Phân tách Private (RFC1918 như `10.0.0.0/8`) và Public IP | Mọi địa chỉ IPv6 trên AWS đều là **duy nhất toàn cầu** (globally unique) |
| **Truy cập Internet một chiều từ Private Subnet** | Cần **NAT Gateway / NAT Instance** (tốn phí theo giờ + phí dữ liệu) | Dùng **Egress-Only Internet Gateway (EIGW)** (không tính phí theo giờ) |
| **Chi phí địa chỉ công cộng** | Public IPv4 bị tính phí theo giờ trên AWS | Địa chỉ IPv6 **miễn phí** |
| **Cấu hình Security Group** | Dùng `0.0.0.0/0` hoặc dải CIDR IPv4 | Dùng `::/0` hoặc dải CIDR IPv6 |
| **Loại bản ghi Route 53** | Bản ghi `A` | Bản ghi `AAAA` |

## 3. Các dịch vụ / tính năng AWS chưa hỗ trợ hoặc còn hạn chế với IPv6
Mặc dù các dịch vụ mạng lõi (VPC, ALB, Route 53) đã hỗ trợ tốt IPv6, vẫn còn nhiều dịch vụ hoặc tính năng trên AWS chưa hỗ trợ thuần IPv6, đòi hỏi duy trì mô hình Dual-Stack hoặc dùng DNS64/NAT64:
1. **Amazon DynamoDB (Public Endpoints):** Endpoint công cộng của DynamoDB chưa hỗ trợ thuần IPv6; các tài nguyên chỉ dùng IPv6 cần đi qua NAT64/DNS64 hoặc proxy để truy cập.
2. **AWS Systems Manager (SSM):** SSM Agent và một số endpoint cốt lõi vẫn yêu cầu kết nối IPv4 nếu không cấu hình thêm VPC Endpoint hoặc NAT64.
3. **Amazon ECR (Public / Registry Endpoints):** Việc kéo container image qua đường dẫn công cộng thuần IPv6 vẫn còn một số hạn chế, thường cần fallback sang IPv4.
4. **AWS Client VPN:** Chưa hỗ trợ định tuyến lưu lượng thuần IPv6 từ phía máy khách một cách đầy đủ.
5. **Classic Load Balancer (CLB) và một số chế độ NLB:** Classic Load Balancer có nhiều giới hạn cũ so với ALB; một số chế độ xử lý giao thức (như UDP) trên Network Load Balancer có hạn chế khi chuyển sang chế độ Dual-Stack.
6. **VPC Reachability Analyzer:** Các đường dẫn mạng thuần IPv6 phức tạp hoặc đi qua nhiều cổng kết nối còn một số hạn chế phân tích so với IPv4.
