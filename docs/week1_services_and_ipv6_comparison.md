# Week 1: AWS Services Study & IPv4 vs. IPv6 Comparison

## 1. Core Services Studied
- **Amazon VPC (Dual-Stack):** Supports assigning both an IPv4 CIDR (`10.0.0.0/16`) and an Amazon-provided IPv6 CIDR (`/56`), partitioned into `/64` subnets across Availability Zones.
- **Internet Gateway (IGW):** Provides bidirectional internet routing for both IPv4 (`0.0.0.0/0`) and IPv6 (`::/0`) in Public Subnets.
- **Egress-Only Internet Gateway (EIGW):** A stateful, horizontally scaled gateway dedicated to **IPv6**. It allows instances in Private Subnets to initiate outbound IPv6 connections to the internet while blocking inbound connections initiated from the internet (similar in purpose to a NAT Gateway for IPv4, but without NAT translation because IPv6 addresses are globally unique).
- **Elastic Load Balancing (Dual-Stack ALB):** Supports `dualstack` IP address type to accept both IPv4 and IPv6 client traffic and forward requests to target groups.
- **Amazon EC2:** Supports assigning IPv6 addresses from the subnet's `/64` CIDR along with private/public IPv4 addresses, using `LabInstanceProfile` in Learner Lab.
- **Amazon Route 53:** Supports `AAAA` records for IPv6 and `A` records for IPv4 in Private Hosted Zones linked to the VPC.

## 2. IPv4 vs. IPv6 Comparison on AWS

| Aspect | IPv4 on AWS | IPv6 on AWS |
|---|---|---|
| **Address Size & Format** | 32-bit dotted decimal (e.g., `10.0.0.0/16`) | 128-bit hexadecimal (e.g., `2600:1f18:7516:ec00::/56`) |
| **VPC / Subnet CIDR** | VPC `/16` to `/28`; Subnet `/16` to `/28` | VPC `/56` (Amazon-provided); Subnet fixed `/64` |
| **Address Scope** | Private RFC1918 (`10.0.0.0/8`, etc.) + Public IPs | All AWS IPv6 addresses are **globally unique** (no private RFC1918 equivalent) |
| **Private Outbound Internet** | Requires NAT Gateway / NAT Instance (hourly + data fees) | Uses **Egress-Only Internet Gateway (EIGW)** (no hourly charge) |
| **Public IP Cost** | Public IPv4 addresses incur hourly billing on AWS | IPv6 addresses are **free** |
| **Security Groups** | Rules use `0.0.0.0/0` or IPv4 CIDRs | Rules use `::/0` or IPv6 CIDRs |
| **Route 53 Record Type** | `A` record | `AAAA` record |

## 3. AWS Services / Features with IPv6 Limitations or No Native IPv6 Support
While core networking services (VPC, ALB, Route 53) support IPv6, several AWS services or sub-features still lack native IPv6 endpoints or have limitations:
1. **Amazon DynamoDB (Public Endpoints):** Public service endpoints historically lack native IPv6 support, requiring IPv6-only workloads to use DNS64/NAT64 or a proxy to reach DynamoDB.
2. **AWS Systems Manager (SSM):** SSM Agent and core endpoints historically require IPv4 connectivity unless using VPC endpoints/NAT64 workarounds.
3. **Amazon ECR (Public/Registry Endpoints):** Pulling container images over pure IPv6 public paths can encounter gaps requiring dual-stack or IPv4 fallback.
4. **AWS Client VPN:** Does not seamlessly support native IPv6 client traffic routing.
5. **Classic Load Balancer (CLB) / Certain NLB Modes:** Classic Load Balancer has legacy limitations compared to ALB, and specific Network Load Balancer protocol handlers (such as UDP in certain configurations) have restrictions in dual-stack mode.
6. **VPC Reachability Analyzer:** Complex IPv6-only or cross-gateway paths have historically had limited support compared to IPv4.
