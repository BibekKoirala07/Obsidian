
ip a              my IP, interfaces, MAC
ip route          gateway, routing table
ip neigh          ARP: IP to MAC
ping host         ICMP, reachable, latency
traceroute host   hops, TTL, path
dig domain        DNS: A NS MX TTL
resolvectl status DNS server in use
ss -tulnp         open ports, PID, TCP/UDP
nc -zv host 80    is this port open
curl -I url       HTTP status + headers
curl -v https://x DNS, TCP, TLS, HTTP steps
sudo tcpdump -i any port 53   raw packets
sudo ufw status   firewall rules

# **Linux Networking Commands Cheat Sheet**

## **1. Network interfaces**

```
ip a
ip addr
ip link
ip link show
ip -br addr
ip -br link
ifconfig
```

## **2. IP addresses**

```
hostname -I
hostname -i
ip addr show
ip -4 addr
ip -6 addr
```

## **3. Routing and gateways**

```
ip route
ip route show
ip route get 8.8.8.8
ip route list
ip rule
route -n
```

## **4. Connectivity testing**

```
ping google.com
ping -c 4 8.8.8.8
ping -I eth0 google.com
tracepath google.com
traceroute google.com
mtr google.com
```

## **5. DNS**

```
dig google.com
dig google.com A
dig google.com AAAA
dig google.com MX
dig google.com NS
dig google.com TXT
nslookup google.com
host google.com
getent hosts google.com
resolvectl status
resolvectl query google.com
```

## **6. Ports and sockets**

```
ss -tuln
ss -tulnp
ss -tlnp
ss -tunap
ss -s
netstat -tulnp
lsof -i
lsof -i :3000
fuser -n tcp 3000
```

## **7. TCP / UDP testing**

```
nc -zv localhost 3000
nc -zv google.com 443
nc -l 8080
nc -u localhost 8080
telnet google.com 80
```

## **8. HTTP / HTTPS requests**

```
curl google.com
curl -I https://google.com
curl -v https://google.com
curl -L https://google.com
curl -X GET https://example.com
curl -X POST https://example.com
wget https://example.com
```

## **9. MAC addresses and ARP**

```
ip neigh
ip neigh show
arp -a
ip link show
```

## **10. Packet capturing**

```
sudo tcpdump -i any
sudo tcpdump -i eth0
sudo tcpdump -i any port 80
sudo tcpdump -i any port 443
sudo tcpdump -i any host 8.8.8.8
sudo tcpdump -n
sudo tcpdump -A
```

## **11. Firewall**

```
sudo ufw status
sudo ufw status verbose
sudo ufw enable
sudo ufw disable
sudo ufw allow 3000
sudo ufw deny 3000
sudo ufw delete allow 3000
sudo iptables -L -n -v
sudo nft list ruleset
```

## **12. Network configuration**

```
nmcli device status
nmcli connection show
nmcli device show
nmcli networking
sudo systemctl restart NetworkManager
resolvectl status
cat /etc/resolv.conf
cat /etc/hosts
```

## **13. Network diagnostics**

```
ethtool eth0
ip -s link
ss -s
dmesg | grep -i network
journalctl -u NetworkManager
journalctl -k
```

## **14. SSH and remote access**

```
ssh user@server
ssh -v user@server
ssh -p 2222 user@server
scp file.txt user@server:/tmp/
scp user@server:/tmp/file.txt .
sftp user@server
```

## **15. Advanced networking**

```
ip netns list
ip netns add test
ip netns exec test ip a
ip link add
ip tuntap
bridge link
bridge vlan show
ip -d link
ip monitor
```

## **16. Useful network files**

```
cat /etc/hosts
cat /etc/hostname
cat /etc/resolv.conf
cat /etc/nsswitch.conf
cat /proc/net/dev
cat /proc/net/route
```

**Ubuntu installation for commonly missing tools:**

```
sudo apt install iproute2 iputils-ping dnsutils traceroute mtr-tiny net-tools tcpdump nmap netcat-openbsd lsof ethtool
```