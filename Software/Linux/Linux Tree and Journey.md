whoami/id
id root
Home/root directory
touch
">"(redirect) and . in hidden file 

cat -n /tmp/hello
	head -n1 /tmp/hello
	
### File Management
In linux everything is a file or can be accessed through a file-like-interface. Like process isn't a file right but you can see information about that process through interface such as `proc`.

Every file has user(u) and associated group(g).
### User Group and Permissions
There are three person in linux. One is user(u) himself, Another one is group(g) and other is the person who is neither the user and neither the group(o). We need to take care of all three cases. 
```
rwxrwxrwx
```
handles that case. it mentions the privilege for all those person.

When we type `ls -l`
```linux
drwxrwxr-x 5 bibek(user) bibek(group) 4096(size) Aug 11  2025 venv
-rw-rwxr-x 1 bibek(user) root(group)  4186(size) Dec 10 20:19 webhook_secret.sh
```
Here
```linux
d = - directory, - = file
rwx = read/write/execute

first three rwx(also call as modes) is for user(owner), second set is for user group and three one is for other people who aren't user and user group
```
so, if we want to changes the modes then we can type
```linux
sudo chmod u+x script.sh (for fle) // u is for user, g for group
+ is for add that priviledge. x is for execute
  
sudo chmod u=rwx script.sh
``` 
that `1` and `3` is the hard link count. Just a way of telling how many filename point to that exact file's data in our drive. 3 is minimum for directory cuz inside the directory we will always have `.` inside itself, and it is pointed by parent directory and if you make subdirectory, it will have `..` that point to the directory. 

And we can also change the owner also
```
sudo chown(change owner) owner:group filename/directory
```
We can change the owner using `chown` command. Suppose if you type
```
sudo chown bibek:group filename
```
What it does it it changes the owner and group from previous whatever it was to `bibek:group`.

Things to consider. 
- Just because you change the owner of directory, the owner of child directory and files willn't change at all. You need to recursively change the owner or group of directory for it's children to change their owner and group. 


So when the file is created, who decides the permission ? For that we need to understand the concept called `umask`. It controls which permission bits are removed from the default permissions when new files and directories are created. 
```
bibek@bibek-Aspire-E5-576G:~$ umask
0002
```

### Process
A process is a running instance of a program, together with its memory, credentials, open resources, and execution state. Linux identifies each live process with a numeric process ID, or PID. A PID is unique among processes that exist at the same time, but the kernel can reuse it after a process exits.

When you execute it, Linux creates a process that has:

- A process ID (PID).
    
- Its own virtual address space.
    
- CPU execution state.
    
- Memory allocations.
    
- Open files and sockets.
    
- Environment variables.
    
- Security credentials.
    
- Relationships with other processes.
    

**Important:** A process is not simply a program loaded into RAM. It is an execution environment managed by the operating system.


First we need to understand what is process and program.

What exactly does Linux manage?

When Linux creates a process, it doesn't simply put your JavaScript file into memory and execute it.

Linux maintains information about that process.

Some important things include:

- PID: Process ID.
    
- PPID: Parent Process ID.
    
- Memory mappings: Which regions of virtual memory belong to the process.
    
- CPU execution state: Where execution should resume.
    
- Open file descriptors: Files, sockets, pipes, etc.
    
- Credentials: User and group permissions.
    
- Scheduling information: When the process gets CPU time.
    
- Signal information: Signals sent to the process.
  

### Networking Nomad

Computers have "Addresses" just like houses.

- **Network Interface**: The "Mailbox" (Door).
- **IP Address**: The "House Number".

In this lab, you will check your "Door" and "House Number" using the `ip` command.

Networking becomes much easier once you separate the layers in your mind: interfaces are connection points, addresses identify those points, and later tools like routing and DNS build on top of that.

```linux
ip link show

ip addr show
it even shows subnet masks
```

Modern Linux systems may use different naming styles for interfaces, but the underlying idea stays the same: each interface represents a distinct network connection point.

An IP address identifies a host on a network, while the subnet prefix helps define which addresses are considered local to that network segment.

Loopback is a very important concept because it proves that networking is not only about external cables and routers. The system also has an internal network path to itself.

# Summary

In this lab, you inspected your system's "ID Card".

1. **`ip link`**: Showed your hardware interfaces (The doors).
2. **`ip addr`**: Showed your IP addresses (The house numbers).
3. **`lo` (Loopback)**: The internal interface (`127.0.0.1`) for talking to yourself.
4. **`eth0`** or **`eth1`**: The primary interface for talking to the world.

Next time someone asks "What's your server's IP?", you know exactly which command to run!

# Ping Gateway (Troubleshooting)

Internet down? Check your local router (Gateway).

Find Gateway IP:

```bash
ip route | grep default
```

(Format: `default via 172.19.0.1 ...`)

Ping the Gateway (Replace IP):

```bash
ping -c 4 172.19.0.1
```

**Logic:**

- Ping Gateway OK + Ping Google Fail = ISP/Internet Issue.
- Ping Gateway Fail = Local Network/Wifi Issue.

This layered approach is one of the most useful beginner troubleshooting habits. Test the nearest dependency first, then move outward.

# Check Packet Loss

Look at the summary line: `4 packets transmitted, 4 received, 0% packet loss`

**Scorecard:**

- **0% Loss**: Perfect.
- **1-5% Loss**: Unstable (Laggy).
- **100% Loss**: Disconnected.

This tells you if the internet is "Slow" or "Broken".

Packet loss is often more revealing than a single slow response, because repeated lost packets suggest instability rather than just one delayed reply.

# Summary

In this lab, you used the **Sonar** method (`ping`) to test your network.

1. **Ping Google (`8.8.8.8`)**: Verified you can reach the outside world.
2. **Ping Gateway**: Verified you can reach your local router.
3. **Analyzed Loss**: Checked if the connection is reliable or "glitchy".

Troubleshooting network issues always starts here. If you can `ping` it, you can (usually) reach it!

Hey! 👋 I'm Labby, your learning assistant. Welcome to the lab "DNS Troubleshooting".

# Introduction

**DNS (Domain Name System)** is the Internet's Phonebook.

It translates names (`google.com`) to numbers (`142.250.190.46`).

If the phonebook is missing, you can't find websites even if the internet works.

That is why DNS problems can feel deceptive. A machine may have working IP connectivity but still appear "offline" to users because names are no longer resolving.

In this lab, you will:

1. **Look up** an IP (`host`).
2. **Check settings** (`/etc/resolv.conf`).
3. **Reverse lookup** (`dig`).
   
   # DNS Lookup (host)

Ask the phonebook: "What is the IP for `google.com`?"

```bash
host google.com
```

**Output:**

`google.com has address ...`

If it works, your DNS is healthy.

More precisely, it shows that name-to-address lookup is working for that query using your current resolver configuration.

If it hangs or fails, your "phonebook" is broken.

# Check DNS Settings (/etc/resolv.conf)

Which phonebook are you using?

Check `/etc/resolv.conf`.

```bash
cat /etc/resolv.conf
```

Look for `nameserver`:

- `nameserver 8.8.8.8`: Using Google directly.
- `nameserver 127.0.0.X`: Using a local proxy (Systemd-resolved).

This file tells you which resolver the system will ask for DNS answers, which makes it a central place to inspect when name lookups fail.

# Reverse Lookup (dig -x)

Who owns IP `8.8.8.8`?

Use `dig -x` (Reverse).

```bash
dig -x 8.8.8.8
```

**Answer Section:**

`8.8.8.8.in-addr.arpa. ... PTR dns.google.`

It belongs to Google.

Reverse lookups are useful because they answer the opposite question: not "What address belongs to this name?" but "What name, if any, is associated with this address?"

Hey! 👋 I'm Labby, your learning assistant. Welcome to the lab "Listening Ports and Services".

# Introduction

**Analogy: Office Building**

- **IP Address**: Building Address.
- **Port**: Suite Number.
- **Service**: Business in the suite.

If a Port is **Listening** (Open), the service is ready.

If it is **Closed**, nobody answers.

In this lab, you will use `ss` (Socket Statistics) to inspect open ports.

This is an important layer in networking. IP addresses identify the machine, but ports identify the specific service on that machine.