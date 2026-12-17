#!/usr/bin/env bash
# Kich ban kiem thu ket noi IPv4/IPv6 cho do an Designing a Dual-Stack IPv4/IPv6 VPC
# Sinh vien: Doan Thanh Liem (24110270) | Region: us-east-1

set -u

DOMAIN="dualstack.internal"
ALB_HOST="app.${DOMAIN}"

echo "============================================================"
echo "1. THONG TIN DIA CHI IP TREN MAY HIEN TAI"
echo "============================================================"
hostname
ip -4 -brief addr show scope global
ip -6 -brief addr show scope global

echo ""
echo "============================================================"
echo "2. KIEM THU PHAN GIAI DNS ROUTE 53 PRIVATE HOSTED ZONE"
echo "============================================================"
for host in "web1.${DOMAIN}" "web2.${DOMAIN}" "${ALB_HOST}"; do
    echo "--- ${host} (AAAA - IPv6) ---"
    dig +short AAAA "${host}"
    echo "--- ${host} (A - IPv4) ---"
    dig +short A "${host}"
done

echo ""
echo "============================================================"
echo "3. KIEM THU DUAL-STACK ALB QUA IPv4 VA IPv6"
echo "============================================================"
echo "--- Goi ALB bang IPv4 (curl -4) ---"
for i in 1 2; do
    echo "[Lan ${i}]"
    curl -4 -s --max-time 5 "http://${ALB_HOST}"
done

echo "--- Goi ALB bang IPv6 (curl -6) ---"
for i in 1 2; do
    echo "[Lan ${i}]"
    curl -6 -s --max-time 5 "http://${ALB_HOST}"
done

echo ""
echo "============================================================"
echo "4. KIEM THU KET NOI OUTBOUND INTERNET (IPv6 vs IPv4)"
echo "============================================================"
echo "--- Outbound IPv6 (qua IGW hoac EIGW) ---"
curl -6 -s --max-time 5 https://ipv6.icanhazip.com && echo " => IPv6 Outbound: OK" || echo " => IPv6 Outbound: FAILED"

echo "--- Outbound IPv4 (thanh cong tren Public, timeout tren Private khong co NAT GW) ---"
curl -4 -s --max-time 5 https://ipv4.icanhazip.com && echo " => IPv4 Outbound: OK" || echo " => IPv4 Outbound: BLOCKED/TIMEOUT (dung ky vong o Private Subnet)"

echo ""
echo "============================================================"
echo "5. KIEM THU ICMPv6 (ping6) NOI BO VPC"
echo "============================================================"
ping -6 -c 3 "web1.${DOMAIN}" || true
ping -6 -c 3 "web2.${DOMAIN}" || true
