Absolutely. And I want to approach this a little differently from a typical Linux networking tutorial.

Since you're a backend developer, I don't want you to simply memorize commands like `ping`, `curl`, `ip`, and `ss`. I want you to understand **what is happening inside your machine and across a network when you execute those commands.**

By the end, you should be able to:

- Investigate why a server isn't reachable.
    
- Understand IP addresses, ports, interfaces, routing and DNS.
    
- Diagnose connection refused, timeout and DNS resolution errors.
    
- Understand how your Linux machine communicates with other machines.
    
- Investigate network issues in backend applications.
    
- Have a foundation for Docker networking, reverse proxies, firewalls and DevOps.
    

We'll use Ubuntu and its terminal.

# **Linux networking — learning roadmap**

Think of networking as several layers. Each group of commands helps you investigate a different part of the communication process.

## **The networking journey**

1. **1. Network interfaces**
    
    How your machine connects to a network.
    
    `ip`, `ip link`, `ip addr`, `ip -br`
    
2. **2. IP addresses and subnetting**
    
    How machines identify each other.
    
    `ip addr`, `ip route`, `ipcalc`
    
3. **3. Connectivity testing**
    
    How to check whether another machine is reachable.
    
    `ping`, `tracepath`, `traceroute`, `mtr`
    
4. **4. DNS**
    
    How domain names become IP addresses.
    
    `dig`, `nslookup`, `host`, `getent`
    
5. **5. Ports and sockets**
    
    How applications communicate through ports.
    
    `ss`, `lsof`, `nc`, `fuser`
    
6. **6. HTTP and network requests**
    
    What happens when your backend calls an API.
    
    `curl`, `wget`, `openssl s_client`
    
7. **7. Routing and gateways**
    
    How packets find their destination.
    
    `ip route`, `ip neigh`, `tracepath`
    
8. **8. Packet inspection**
    
    How to actually see network traffic.
    
    `tcpdump`, `wireshark`, `tshark`
    
9. **9. Network configuration and security**
    
    Firewalls, DNS configuration, interfaces and network rules.
    
    `ufw`, `iptables`, `nft`, `resolvectl`, `nmcli`
    
10. **10. Advanced networking**
    
    Network namespaces, bridges, VPNs, proxies and Docker networking.
    
    `ip netns`, `bridge`, `ethtool`, `ip tuntap`
    

Let's build the understanding in order rather than jumping between unrelated commands.

# **Part 1 — Understanding your machine's network**

Before learning commands, understand this simple picture:

## **How your machine connects to the internet**

**Your Ubuntu machine**

Applications: Browser, Node.js, NestJS, etc.

Network interface (Wi-Fi / Ethernet)

**Router**

Your local network's gateway

**Internet**

Other networks, servers and services

Your computer doesn't magically connect to the internet. It uses network interfaces to send and receive data.

## **1. Network interfaces**

A network interface is a connection point through which your computer communicates with a network.

Common interfaces:

|Interface|Meaning|
|---|---|
|`lo`|Loopback (your own machine)|
|`eth0`|Ethernet|
|`enp3s0`|Ethernet (predictable naming)|
|`wlan0`|Wi-Fi|
|`wlp2s0`|Wi-Fi (predictable naming)|
|`docker0`|Docker bridge|
|`tun0`|Common VPN interface|

Your interface names might be different.

### **Commands**

**A. List network interfaces**

```
ip link
```

This displays network interfaces and their link-layer information.

**B. Display IP addresses**

```
ip addr
```

Or:

```
ip a
```

**C. Display a compact version**

```
ip -br addr
```

This is one of the most useful commands to remember.

**D. Display interface details**

```
ip link show
```

**E. Bring an interface up or down**

```
sudo ip link set enp3s0 up
sudo ip link set enp3s0 down
```

Replace `enp3s0` with your actual interface name. These are temporary runtime changes, not persistent network configuration.

### **What should you understand?**

When you run `ip addr`, you might see something like:

```
1: lo: <LOOPBACK,UP>
    inet 127.0.0.1/8

2: wlp2s0: <BROADCAST,MULTICAST,UP>
    link/ether aa:bb:cc:dd:ee:ff
    inet 192.168.1.105/24
```

Understand these:

- `lo`: Your machine talking to itself.
    
- `wlp2s0`: Your Wi-Fi interface.
    
- `UP`: Interface is administratively enabled.
    
- `127.0.0.1`: Loopback IP.
    
- `192.168.1.105`: Your local network IP.
    
- `aa:bb:cc:dd:ee:ff`: MAC address.
    
- `/24`: Network prefix length.
    

Important distinction: an interface being `UP` doesn't necessarily mean it has internet connectivity.

## **2. IP address, MAC address and subnet**

These three concepts are fundamental.

**IP address:** Identifies a network endpoint at the IP layer.

**MAC address:** Identifies a network interface at the link layer.

**Subnet:** Defines which IP addresses belong to a particular network.

For example:

```
Your IP:       192.168.1.105
Subnet:        192.168.1.0/24
Gateway:       192.168.1.1
```

Your machine has an IP address in the local network. Your router usually acts as the gateway through which traffic reaches other networks.

Useful commands:

```
ip addr
ip route
ip neigh
```

We'll investigate the last two properly in the routing section.

## **3. Test network connectivity**

Now let's find out whether your machine can communicate with other machines.

### `ping`

```
ping google.com
```

Send ICMP echo requests and observe replies.

Stop it with `Ctrl + C`.

Try:

```
ping -c 4 google.com
ping -c 4 8.8.8.8
ping -c 4 127.0.0.1
```

Notice the difference:

- `127.0.0.1`: Tests your local TCP/IP stack.
    
- `8.8.8.8`: Tests connectivity to a public IP address.
    
- `google.com`: Tests connectivity involving DNS resolution too.
    

A failed ping doesn't always mean a server is unavailable. ICMP traffic can be blocked.

### `tracepath`

```
tracepath google.com
```

Shows the network hops packets take toward a destination.

You can also encounter:

```
traceroute google.com
mtr google.com
```

`mtr` combines traceroute-style path discovery with ongoing connectivity statistics.

## **4. DNS — domain name resolution**

You type:

```
google.com
```

But network communication needs an IP destination.

DNS helps translate domain names into IP addresses.

Commands:

```
nslookup google.com
dig google.com
host google.com
getent hosts google.com
```

A particularly useful command:

```
dig google.com A
```

Here, `A` means IPv4 address record.

Other DNS record types you'll encounter:

|Record|Purpose|
|---|---|
|A|IPv4 address|
|AAAA|IPv6 address|
|MX|Mail server|
|CNAME|Alias|
|NS|Authoritative name server|
|TXT|Text records, verification, SPF, etc.|
|PTR|Reverse DNS lookup|

Try:

```
dig google.com MX
dig google.com NS
dig google.com TXT
```

Also learn:

```
cat /etc/resolv.conf
resolvectl status
```

These help you investigate DNS configuration and the resolver on Ubuntu.

## **5. Your first networking investigation**

Let's make this practical. Open your Ubuntu terminal and execute these commands.

**Practical exercise 01**

Beginner

0 / 10 completed

0%

ip -br addr

ip link

ip route

ip neigh

ping -c 4 127.0.0.1

ping -c 4 8.8.8.8

ping -c 4 google.com

dig google.com

getent hosts google.com

resolvectl status

Reset checklist

After executing them, answer these five questions:

1. What is your Wi-Fi interface name?
    
2. What is your local IP address?
    
3. What is your default gateway?
    
4. What happens when you ping `127.0.0.1` versus `8.8.8.8`?
    
5. What is the difference between `dig google.com` and `getent hosts google.com`?
    

Don't worry if you cannot answer everything. That's the point of the exercise.

# **Part 2 — What comes next?**

Once you understand the first section, we'll move into something particularly important for backend developers.

## **Ports, sockets and listening servers**

[What is Socket? A Developer’s Guide to Sockets: Explained Like You’re 5 (With Code) | by Sudarshan Mondal | Medium](https://images.openai.com/static-rsc-4/Zpsxxr3gweP4iMYprZQvM8PlZKlcEGiGyYV1Jkz0N5g-65EafdeHkmrTtTjrk8cQ7SrI3RH9nDLqH1zWMG8qXCXAdA_r7e1B_jkotMV6FvVDG_Z6eq3gzX_MTzjNiHMF1LSNjAPTh10oMsP2qXTXUyLSCbaVNYNG5yTcLdcAu1k?purpose=inline)

[medium.com](https://medium.com/%40sudarshaana/what-is-socket-a-developers-guide-to-sockets-explained-like-you-re-5-with-code-7bf8fd8fdad7?utm_source=chatgpt.com)

Imagine your NestJS application runs on:

```
localhost:3000
```

We'll learn to investigate:

```
ss -tulnp
ss -tlnp
lsof -i :3000
sudo fuser -n tcp 3000
nc -zv localhost 3000
```

And understand:

- TCP vs UDP.
    
- Listening vs established connections.
    
- Localhost vs `0.0.0.0`.
    
- Why `EADDRINUSE` happens.
    
- Why connection refused happens.
    
- How to identify which process owns a port.
    

**One important rule:** Don't try to memorize 50 commands today. Understand what each command investigates, what information it returns, and when you'd use it to diagnose a real problem.

Start with Part 1. Send me your terminal outputs (especially `ip -br addr` and `ip route`), and we'll investigate your actual network before moving to ports and sockets.