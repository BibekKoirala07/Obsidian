whoami/id
id root
Home/root directory
touch
">"(redirect) and . in hidden file 

cat -n /tmp/hello
	head -n1 /tmp/hello

### Architecture

### File Management
In linux everything is a file or can be accessed through a file-like-interface. eg, process isn't a file but you can see information about that process through interface such as `proc`.

###### Index node `inode`
An Index node `inode` is a file system data structure that stores meta data about a file or directly. A filename isn't a file itself. It is just a entry in a directory that references an `inode`. 
It stores file type, file size, owner, group Ids, access and modification and change timestamps, number of hard links, reference or mapping to data blocks and other things. 

You can check `inode` using `ls -il`
```linux
12588459 drwxr-xr-x  4 ebpearls ebpearls  4096 दिसम्बर  3 15:18  Videos
12620514 -rw-rw-r--  1 ebpearls ebpearls   714 अक्टूबर  15 14:34  webhook-response.json
```
For more detailed information about files, you can type `stat webhook-response.json`. and you will get 
```linux
ebpearls@ebpadmin-OptiPlex-3090:~$ stat webhook-response.json 
  File: webhook-response.json
  Size: 714       	Blocks: 8          IO Block: 4096   regular file
Device: 802h/2050d	Inode: 12620514    Links: 1
Access: (0664/-rw-rw-r--)  Uid: ( 1001/ebpearls)   Gid: ( 1001/ebpearls)
Access: 2026-12-09 15:57:52.938167302 +0545
Modify: 2026-10-15 14:34:06.374402087 +0545
Change: 2026-10-15 14:34:06.374402087 +0545
 Birth: 2026-10-15 14:17:29.295596092 +0545
```
An inode number is unique within its filesystem while allocated, but across the entire Linux system. 

There are two ways of referencing files. They are Hard Link and Symbolic Link. 
![[Pasted image 20261231105340.png]]
![[Pasted image 20261231105402.png]]
WE can create two hard link like this
```linux
echo "hello Backend" > original.txt
ls original.txt backup.txt
```
and for `ls -li`, we might get
```linux
10582 original.txt
10582 backup.txt
```
As you can see, they have same `inode`. 
If you delete one, you can still see content from another.
```linux
rm original.txt
cat backup.txt
```
We still get result. The actual data remains accessible through the other hard link. 

Now for symbolic link(`synlink`)
```linux
ln -s original.txt shortcut.txt
```
if the `original.txt` is deleted, `shortcut.txt` becomes dangling symbolic link. 

Let's see the use case ok
```linux
/opt/backend/
├── releases/
│   ├── v1/
│   ├── v2/
│   └── v3/
└── current -> releases/v3/
```
You can switch the `current` symlink on the same file system.  


Another important concepts in file is File Descriptors
###### File Descriptors (FDs)
A file descriptor is a a integer what a process uses to refrence an open file or another I/O resoource. 

Whenever a backend opens a file, creates a socket or accept a network connection, it normally users a FD.

Every process generallystarts with three standard file descriptors:

| FD   | Name                   | Purpose                     |
| ---- | ---------------------- | --------------------------- |
| `0`  | stdin                  | Standard input              |
| `1`  | stdout                 | Standard output             |
| `2`  | stderr                 | Standard error              |
| `3+` | Additional descriptors | Files, sockets, pipes, etc. |
![[Pasted image 20261231111213.png]]

### User Groups
We can create new user using 
```bash
sudo useradd -m joker
joker:x:5001:5001::/home/joker:/bin/sh
```
So it shows username: password(stored somewhere else):userId:groupId:home-directory:default-shell

Behind the scenes, Linux stores encrypted passwords in a secure file called `/etc/shadow`. This is more secure than storing them in the `/etc/passwd` file where anyone could see them.

==Very important==
When we create the user, the user `joker` is using its default shell(the program which interprets and run commands we type in terminal).You can see by default, it is using `/bin/sh` as the shell. Bourne Shell is a basic shell that present on UNIX-like system. `bash` offer more feature and is general more user friendly. We can change the `sh` to `bash`. `bash` has more advanced scripting capabilities, more intuitive command line interface etc. 

You can change it using 
```sh
sudo usermod -s /bin/bash joker
```
Now you can check it using 
```bash
sudo grep -w 'joker' /etc/passwd
```
We should see `bin/bash` at the end of point. 

You can add `joker` user to `sudo` group to give administrative privilege. sudo group can install and update software. they can modify system configurations. They can modify user accounts also. 

So why add user to `sudo` group ? One of the reason is convenience, Accountability and Security. Users in sudo group can use sudo without needing to know root password. They use their own password instead which is convenient and secure. Also each sudo commands logs who ran the command also thus accountability. Imagine sharing the root password between different user. Just tedious. 

You can lock the certain user and unlock them when you need to do that. 
```bash
sudo passwd -l joker

sudo -u joker // locks the user, you cannot user it now

sudo passwd -u joker
```

After this you can delete the user also 
```bash
sudo userdel -r bob
```


Every file has user(u, UID), associated group(g, GID) and permissions. The system does store numeric Id though. those name are just for friendly display. 

There are three person in linux. One is owner user(u) himself, Another one is group(g) and other is the person who is neither the user and neither the group(o).

Each user has a primary group and may also belong to supplementary groups also. 

```linux
ebpearls@ebpadmin-OptiPlex-3090:~$ id
uid=1001(ebpearls) gid=1001(ebpearls) groups=1001(ebpearls),27(sudo),1002(docker)
```
so my UID is 1001 which is ebpearls. my group is also 1001 which is also name ebpearls. And you can see my primary group is `ebpearls` and supplementary group are `sudo` and `docker`.  That means I am allowed to use `sudo` command allowed by the system's `sudo` settings and also `docker` command.

Now what if there was no `sudo` or `docker` ? In many system, the commands like `docker ps` would fail. For `sudo`, it's access is controlled by system's sudo configuration. Membership in `sudo` group is a common way to grant it, but an administrator can grant permission directly to a user or through another group.
### Permissions
 We need to take care of all three cases. 
```
rwxrwxrwx
```
handles that case. it mentions the privilege for all those person.

For `script.sh`, Linux checks the permission class that applies to the person trying to run it:
1. If the person owns the file, Linux checks the **owner** `x` bit.
2. Otherwise, if the person belongs to the file’s group, Linux checks the **group** `x` bit.
3. Otherwise, Linux checks the **other** `x` bit.

When we type `ls -l`
```linux
drwxrwxr-x 5 bibek(user) bibek(group) 4096(size) Aug 11  2025 venv
-rw-rwxr-x 1 bibek(user) root(group)  4186(size) Dec 10 20:19 webhook_secret.sh
```
Here
```linux
d = - directory, - = file, l = symbolilc link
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

### Shell
### Process
A process is a running instance of a program, together with its memory, credentials, open resources, and execution state. Linux identifies each live process with a numeric process ID, or PID. A PID is unique among processes that exist at the same time, but the kernel can reuse it after a process exits.

A simple file is just a program. Whether it is `.js` or `.java`. a process is an instance of a program in execution. Each program can have multiple executing process ok. 

Every process has process ID which uniquely describes it while it exists within its PID namespace. 
We need to care about `PID`(process Id), `PPID`(parent process Id) and `CMD` for now.

We also have parent process and child process. Do parent process and child process share variable ? By default, seperate processes have seperate virtual addresss space. Changing an ordinary variable in one process doesn't change it in another process. This isolation is one of the major difference between process and thread. Suppose two node.js process are running the same javascript file containing `let count = 0`. Process A increases it to count to 5. The thing is it willn't be 5 for Process B. 
![[Pasted image 20261231113305.png]]
In short, separate processes normally have isolated memory.

So far, we understand that when we execute a program, Linux creates a process with its own PID, memory and resources.

But the main question is what actually executes the instruction inside a process ? 
The answer is thread. 

A thread is a unit of execution within a process. A normal running userspace process has at least one thread, commonly called the **main thread**.

![[Pasted image 20261231113813.png]]

A process provides the resources and execution environment. A thread executes the instructions. Technically, the Linux scheduler schedules individual threads for execution on the CPU.

We also have single-threaded vs multi-threaded process
![[Pasted image 20261231113952.png]]
Both are process, the difference is the number of execution threads they contains. 

We can see thread like this in linux
```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ sleep 600 &
[1] 81635
ebpearls@ebpadmin-OptiPlex-3090:~$ PID=$!

ebpearls@ebpadmin-OptiPlex-3090:~$ ps -T -p $PID
    PID    SPID TTY          TIME CMD
  81635   81635 pts/0    00:00:00 sleep
```
What you can see is SPID is thread Id(also called TID or LWP). TTY means associated terminal, TIME is CPU time consumed, CMD as usual is command. You can see there is only one row, and PID and SPID are identical, cuz `sleep` is a single threaded process. It's main thread has the same Id as the process. 

But if we run 
```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ node -e "setInterval(() => {}, 1000)" &
[2] 82365
ebpearls@ebpadmin-OptiPlex-3090:~$ NODE_PID=$!

ebpearls@ebpadmin-OptiPlex-3090:~$ ps -T -p $NODE_PID
    PID    SPID TTY          TIME CMD
  82365   82365 pts/0    00:00:00 MainThread
  82365   82366 pts/0    00:00:00 MainThread(just a name)
  82365   82367 pts/0    00:00:00 V8Worker
  82365   82368 pts/0    00:00:00 V8Worker(could be for GC)
  82365   82369 pts/0    00:00:00 V8Worker(could be for compilation)
  82365   82370 pts/0    00:00:00 V8Worker
  82365   82371 pts/0    00:00:00 SignalInspector
ebpearls@ebpadmin-OptiPlex-3090:~$ 
```
Now actual thread count are more. but all the thread have same `PID`, different `SPID` and main thread has same `PID` and `SPID`.  But Node.js is single threaded right ? Yes ordinary js execution in the main Node.js environment is single threaded by default, However, the Node.js runtime itself uses multiple threads internally. ==This is very important==. 

Caution: As we can see there are two Main thread. First one has same `PID` and `SPID`. but not the second one. But we know that main thread will have same `SPID` as `PID` right ? so what is that second thread then ? It is a seperate internal thread which also has the name `Mainthread`. In common Node implementation, this is associated with the runtime's delayed-task scheduler. 

==**Remember: same thread name does not mean same thread.**==

`SignalInspector` is internal thread associated with signal handling for the Node inspector. You can see different responsibilities of internal threads right ? The precise responsibilities of internal threads can vary depending on Node version. We can't determine their complete responsibilities from their names alone. 

Linux provide virtual file system called `/proc`, through which we can inspect running process and their threads. 

```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ ls /proc/$NODE_PID/task
82365  82366  82367  82368  82369  82370  82371

ebpearls@ebpadmin-OptiPlex-3090:~$ grep Threads /proc/$NODE_PID/status
Threads:	7
```
Every directory represent a thread belong to that process. 

But why would we need multiple threads in real life ? 
Consider a simplified example where each task requires three seconds of CPU work for tasks such as generating PDF report, process an upload image, and calculate stats. 

so let's look at example for threads ok. 
![[Pasted image 20261231115513.png]]
![[Pasted image 20261231115528.png]]
![[Pasted image 20261231115542.png]]


| Property       | Process                     | Thread                       |
| -------------- | --------------------------- | ---------------------------- |
| Identification | PID                         | TID                          |
| Memory         | Own address space           | Shares process address space |
| Stack          | Contains thread stacks      | Own stack                    |
| CPU registers  | Associated with its threads | Own register state           |
| Resources      | Own process resources       | Shares process resources     |
| Execution      | Contains execution threads  | Executes instructions        |
| Communication  | Usually requires IPC        | Can use shared memory        |

So where does process store its data ? 
When Linux runs a process, it provides the process with a virtual address space.for now just let's understand four important memory regions only. 
![[Pasted image 20261231120536.png]]
For thread two most important regions are stack and heap. 

Those stacks also have memory, Suppose we have simple function:
```js
function calculate() {
	let a = 10;
	let b = 20;
	return a + b;
}

calculate();
```
When the function is called, the runtime maintains information about that function's execution. This is conceptually represented by a stack frame. When the function finished, its stack frame is removed. 

```js
function first() {
    second();
}

function second() {
    third();
}

function third() {
    console.log("Hello");
}

first();
```
this work by stack. 

![[Pasted image 20261231121538.png]]
Imagine LIFO. Js engines can optmize where variables and function information are actually stored, so this is a conceptual execution model rather than an exact description of V8's memory allocation. 

Now onto next question: Why does each thread need its own stack ? 
Imagine two threads executing two different function at the same time.
```js
generateReport(); // By Thread 1
processImage(): // By Thread 2
```
Both are executing independently. They may be calling different functions, working with different local variables and returning to different instructions. 

Therefore, each thread need its own stack and execution state. But they belong to the same process, so they share the process address space. 
![[Pasted image 20261231122011.png]]

| Resource              | Shared between threads? |
| --------------------- | ----------------------- |
| Heap                  | Yes                     |
| Global variables      | Yes                     |
| Program code          | Yes                     |
| Open file descriptors | Yes                     |
| Stack                 | Each has its own        |
| CPU register state    | Each has its own        |
| Thread ID             | Each has its own        |
A thread's stack is its own execution stack, but it is not protected from other threads in the same address space.

Let's look at our threads in real. 
```java
node -e "setInterval(() => {}, 1000)" &
NODE_PID=$!

cat /proc/$NODE_PID/maps

grep -E '\[heap\]|\[stack\]' /proc/$NODE_PID/maps

55a4c1200000-55a4c1800000 rw-p ... [heap]
7ffdd8e00000-7ffdd8e21000 rw-p ... [stack]
```

The hexadecimal numbers are virtual memory addresses. So why only stack when Node has seven threads ? Modern linux typically labels only the main thread's stack as stack in output. Other thread stacks generally appear as anonymous memory mapping. 

| Field   | Meaning                             |
| ------- | ----------------------------------- |
| VmSize  | Total virtual memory size           |
| VmRSS   | Memory currently resident in RAM    |
| VmData  | Size of data-related memory regions |
| VmStk   | Size of the main stack region       |
| Threads | Number of threads                   |

Also note that `[heap]` does not represent every dynamically allocated memory region. Runtimes like Node.js and Java can allocate memory using other mappings.

We don't need to go deeper into virtual memory right now.

==Another question, why shared memory can be dangerous ? ==
Imagine a shared variable representing a bank account balance
```js
balance = 1000
```
Two threads receive two withdrawal requests of 200 each. the expected balance is 600. But what if both threads access the same variable without proper co ordination ? 

But due to race condition, it could be 800 as while reading both could read 1000.(before first thread could update the balance).

This is an example of a **race condition**, specifically a lost update.
It happens because the result depends on the order in which operations execute.
This is a simplified shared-memory example, but similar problems occur with real database transactions, even when requests are handled by entirely separate processes.

So to Node and Java.
Here is a small preview of why we are learning these concepts.

| Concept             | Java                                            | Node.js                                                  |
| ------------------- | ----------------------------------------------- | -------------------------------------------------------- |
| Application threads | Multiple platform threads can execute Java code | Ordinary JavaScript runs on one main thread by default   |
| Heap                | Java threads can share Java objects             | Worker threads normally have separate JavaScript heaps   |
| Shared memory       | Naturally available between threads             | Explicitly possible using `SharedArrayBuffer`            |
| Race conditions     | Possible                                        | Also possible, including through asynchronous operations |
| Stack               | Individual thread execution stacks              | Individual native thread stack                           |
Even though Node.js worker threads have separate JavaScript heaps, their underlying Linux threads still belong to the same process and share its native address space.

Now the thing is How many things can your CPU actually execute ? We can see our machine. 
```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ lscpu
Architecture:                x86_64
  CPU op-mode(s):            32-bit, 64-bit
  Address sizes:             39 bits physical, 48 bits virtual
  Byte Order:                Little Endian
CPU(s):                      12
  On-line CPU(s) list:       0-11
Caches (sum of all):         
  L1d:                       192 KiB (6 instances)
  L1i:                       192 KiB (6 instances)
  L2:                        1.5 MiB (6 instances)
  L3:                        12 MiB (1 instance)
  
  // or 
  
CPU(s):                  8
Thread(s) per core:      2
Core(s) per socket:      4
Socket(s):               1 // this are examples
```

| Property           | Meaning                                       |
| ------------------ | --------------------------------------------- |
| Socket             | Physical CPU package                          |
| Core               | Physical processing unit inside a CPU         |
| Thread(s) per core | Hardware execution contexts per physical core |
| CPU(s)             | Logical CPUs visible to Linux                 |
Hypothetical CPU
![[Pasted image 20261231124026.png]]

My Work CPU
![[Pasted image 20261231125807.png]]
This device supports Intel Hyper-Threading, which is why Linux sees 12 logical CPU even though you have six physical cores. This means Linux can schedule up to 12 software threads for simultaneous execution, although those threads share physical core resources in pairs.

==🟡**Important distinction:** Hardware threads and software threads are different things.==

A hardware thread is an execution context provided by the CPU. A software thread is an execution unit created and managed by the operating system.

Linux schedules software threads onto logical CPUs.

Two logical CPUs belonging to the same physical core share some hardware resources, so eight logical CPUs are not necessarily as powerful as eight physical cores.

You can also run this to show the number of processing unit available to your current process
```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ nproc
12
```

Suppose our machine has eight logical CPUs. 
and we want to see threads visible to `ps` across our system.
```bash
ebpearls@ebpadmin-OptiPlex-3090:~$ ps -eL --no-headers | wc -l
1778
```
You have only eight logical CPUs, but you have 1778 software threads.

**How is Linux managing all of them?**
The answer is the **Linux scheduler**.

Not all threads need the CPU simultaneously. Many are waiting for something, while others are ready to execute.

==Onto another question of Context Switching==
Suppose we have one logical CPU and three runnable threads.
- Thread A: Node.js
- Thread B: Chrome
- Thread C: Java

The CPU cannot execute all three software threads simultaneously on that one logical CPU.

![[Pasted image 20261231124654.png]]

When Linux switches from one thread to another, it saves the outgoing thread's execution state and restores the incoming thread's execution state.
This is called a **context switch**.
Remember from our previous lesson that each thread has its own CPU register state and stack?
Now you understand why.
Linux needs to remember where a thread stopped so that it can resume execution later without starting from the beginning.

==Not every thread needs the CPU==.
This is probably the most important concept in today's lesson for a backend developer.

Consider the following operations:

| Operation                            | Does it need continuous CPU execution? |
| ------------------------------------ | -------------------------------------- |
| Calculating prime numbers            | Yes                                    |
| Resizing an image                    | Yes, during computation                |
| Waiting for a database response      | No                                     |
| Waiting for an external API response | No                                     |
| Waiting for a timer                  | No                                     |
| Encrypting data                      | Yes, during computation                |
A thread that is waiting for something generally doesn't need to keep executing on the CPU.Linux can schedule another runnable thread instead.
This leads us to **thread states**.


Now onto concurrency vs parallism
Concurrency means making progress on multiple tasks during overlapping periods of time. Concurrency dones't necessarily require multiple threads. 

| Concurrency                            | Parallelism                             |
| -------------------------------------- | --------------------------------------- |
| Multiple tasks in progress             | Multiple tasks executing simultaneously |
| Can work with one thread               | Requires multiple execution resources   |
| Useful for handling many requests      | Useful for heavy computation            |
| Example: asynchronous database queries | Example: parallel image processing      |



==Now onto CPU-bound vs I/O bound tasks. ==


==copied==
## **5. Linux thread states**

Run:

```
ps -eL -o pid,tid,stat,comm | head -20
```

You might see something similar to:

```
  PID   TID STAT COMMAND
    1     1 Ss   systemd
 2100  2100 Sl   chrome
 2100  2101 Sl   chrome
 4500  4500 S    sleep
 8236  8236 R    node
```

For now, understand these states:

|State|Meaning|
|---|---|
|R|Running or ready to run|
|S|Interruptible sleep, waiting for an event|
|D|Uninterruptible sleep, often waiting for I/O|
|T|Stopped or suspended|
|Z|Zombie — terminated but not yet reaped by its parent|

Focus mainly on **R and S** for now.

Typical thread lifecycle. Linux reports both running and runnable threads as R.

When a sleeping thread receives the event it is waiting for, it becomes runnable again. The scheduler can then give it CPU time.

## **6. Practical experiment: Sleeping vs running**

Let's actually observe this on your Linux machine.

### **Experiment A — A sleeping process**

Execute:

```
sleep 600 &
SLEEP_PID=$!
```

Inspect it:

```
ps -p $SLEEP_PID -o pid,stat,pcpu,time,comm
```

Expected output:

```
  PID STAT %CPU     TIME COMMAND
85001 S     0.0 00:00:00 sleep
```

Notice that the process exists, but it is consuming practically no CPU.

It doesn't need to continuously check whether 600 seconds have passed. Linux handles the waiting and wakes it when appropriate.

### **Experiment B — A CPU-intensive process**

Run:

```
yes > /dev/null &
BUSY_PID=$!
```

What does this command do?

The `yes` program continuously generates output. We redirect that output to `/dev/null`, which discards it.

This creates a CPU-intensive process without filling your terminal or creating a large file.

Now run:

```
top -p $SLEEP_PID,$BUSY_PID
```

You should see something similar to:

Illustrative live CPU comparison

**yes**

R

99.8%

**sleep**

S

0.0%

Both are processes. Both have a thread. But their CPU consumption is completely different.

Press `q` to exit `top`, then stop the CPU-intensive process:

```
kill $BUSY_PID
```

And clean up the sleeping process:

```
kill $SLEEP_PID
```

Don't leave the `yes` process running unnecessarily because it continuously consumes CPU.

## **7. What does 100% CPU actually mean?**

This is something many developers misunderstand.

In the default Linux `top` display mode, a single thread consuming an entire logical CPU can show approximately 100% CPU usage.

A multithreaded process can therefore exceed 100%.

**CPU utilization simulator**

Assuming fully CPU-bound threads with no other workloads.Available logical CPUs
24816
Busy threads

**1**

CPU 0

100%

CPU 1

0%

CPU 2

0%

CPU 3

0%

CPU 4

0%

CPU 5

0%

CPU 6

0%

CPU 7

0%

Process CPU usage

# **100****%**

Overall CPU utilization

# **12.5****%**

So if you have eight logical CPUs and your Node.js process shows 100% CPU usage, that could mean it is fully utilizing just one logical CPU while the other seven remain idle.

This becomes particularly important when scaling Node.js applications.

## **8. Can we see actual context switches?**

Yes. Linux exposes this information through `/proc`.

Start another sleeping process:

```
sleep 600 &
PID=$!
```

Run:

```
grep ctxt_switches /proc/$PID/status
```

Example:

```
voluntary_ctxt_switches:       1
nonvoluntary_ctxt_switches:    0
```

There are two types of context switches.

|Type|Meaning|
|---|---|
|Voluntary|A thread gives up the CPU, for example, because it needs to wait for I/O.|
|Involuntary|The scheduler takes the CPU away from a thread, for example, to allow another thread to execute.|

Context switching has a cost. Linux needs to save and restore execution state, and switching can also affect CPU cache efficiency.

This is one reason why creating thousands of unnecessary threads is not always a good idea.

Clean up:

```
kill $PID
```

## **9. Connecting everything to a real backend application**

Imagine a backend API that fetches a user's transactions from a database.

Suppose the entire request takes 500 milliseconds.

|Operation|Time|
|---|---|
|Receive and validate request|5 ms|
|Send database query|5 ms|
|Wait for database|480 ms|
|Process and return response|10 ms|
|Total|500 ms|

480 ms waiting

● CPU work: 4%● Waiting: 96%

The request takes 500 milliseconds, but in this simplified example, the application only needs 20 milliseconds of CPU time.

During those remaining 480 milliseconds, the CPU could be doing other useful work.

Java can allow other runnable threads to execute while a request thread waits. Node.js can use asynchronous I/O to allow its main JavaScript thread to handle other work while a database operation is pending.

Different approaches, but both benefit from the same underlying operating system concepts.

We will explore those approaches properly later.

## **Check your understanding**

**Quick assessment**

0/4 correct

**1****.** **Your machine has 4 logical CPUs and 500 software threads. Can all 500 threads execute CPU instructions simultaneously?**

Yes
No

**2****.** **A thread is sleeping while waiting for a database response. Does it need to continuously consume CPU?**

Yes
No

**3****.** **A process shows 200% CPU usage in top's default display mode. What does that approximately mean?**

It is an error
It is consuming two logical CPUs' worth of CPU time
It is consuming twice the entire machine's CPU capacity

**4****.** **Why does Linux save a thread's register state during a context switch?**

To restart the program
To delete its memory
To resume execution from where it stopped

## **Next lesson: Concurrency vs parallelism**

We are now properly entering **Phase 3**.

In the next lesson, we will understand:

- Concurrency vs parallelism.
    
- CPU-bound vs I/O-bound workloads.
    
- Blocking vs non-blocking execution.
    
- How one thread can manage multiple ongoing tasks.
    
- Why asynchronous execution does not necessarily mean multithreading.
    

These concepts are the bridge between everything we have learned about Linux and how Node.js and Java actually handle backend requests.

For now, share the output of these three commands from your machine:

```
lscpu | grep -E '^CPU\(s\)|Thread\(s\) per core|Core\(s\) per socket|Socket\(s\)'
```

```
nproc
```

```
ps -eL --no-headers | wc -l
```

We can use your actual hardware and thread count to make the next lesson even more practical.

ebpearls@ebpadmin-OptiPlex-3090:~$ lscpu  
Architecture: x86_64  
CPU op-mode(s): 32-bit, 64-bit  
Address sizes: 39 bits physical, 48 bits virtual  
Byte Order: Little Endian  
CPU(s): 12  
On-line CPU(s) list: 0-11  
Vendor ID: GenuineIntel  
Model name: Intel(R) Core(TM) i5-10505 CPU @ 3.20GHz  
CPU family: 6  
Model: 165  
Thread(s) per core: 2  
Core(s) per socket: 6  
Socket(s): 1  
Stepping: 3  
CPU max MHz: 4600.0000  
CPU min MHz: 800.0000  
BogoMIPS: 6399.96  
Flags: fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush dts acpi mmx fxsr sse sse2 ss ht tm pbe syscall nx pdpe1gb rdtscp lm constant_tsc art arch_perfmon peb  
s bts rep_good nopl xtopology nonstop_tsc cpuid aperfmperf pni pclmulqdq dtes64 monitor ds_cpl vmx smx est tm2 ssse3 sdbg fma cx16 xtpr pdcm pcid sse4_1 sse4_2 x2apic movbe popcnt ts  
c_deadline_timer aes xsave avx f16c rdrand lahf_lm abm 3dnowprefetch cpuid_fault epb ssbd ibrs ibpb stibp ibrs_enhanced tpr_shadow flexpriority ept vpid ept_ad fsgsbase tsc_adjust bm  
i1 avx2 smep bmi2 erms invpcid mpx rdseed adx smap clflushopt intel_pt xsaveopt xsavec xgetbv1 xsaves dtherm ida arat pln pts hwp hwp_notify hwp_act_window hwp_epp vnmi md_clear flus  
h_l1d arch_capabilities ibpb_exit_to_user  
Virtualization features:  
Virtualization: VT-x  
Caches (sum of all):  
L1d: 192 KiB (6 instances)  
L1i: 192 KiB (6 instances)  
L2: 1.5 MiB (6 instances)  
L3: 12 MiB (1 instance)  
NUMA:  
NUMA node(s): 1  
NUMA node0 CPU(s): 0-11  
Vulnerabilities:  
Gather data sampling: Mitigation; Microcode  
Indirect target selection: Mitigation; Aligned branch/return thunks  
Itlb multihit: KVM: Mitigation: VMX disabled  
L1tf: Not affected  
Mds: Not affected  
Meltdown: Not affected  
Mmio stale data: Mitigation; Clear CPU buffers; SMT vulnerable  
Reg file data sampling: Not affected  
Retbleed: Mitigation; Enhanced IBRS  
Spec rstack overflow: Not affected  
Spec store bypass: Mitigation; Speculative Store Bypass disabled via prctl  
Spectre v1: Mitigation; usercopy/swapgs barriers and __user pointer sanitization  
Spectre v2: Mitigation; Enhanced / Automatic IBRS; IBPB conditional; PBRSB-eIBRS SW sequence; BHI SW loop, KVM SW loop  
Srbds: Mitigation; Microcode  
Tsa: Not affected  
Tsx async abort: Not affected

Perfect. Now we can use your actual machine instead of hypothetical CPU configurations throughout our remaining lessons.

## **1. Understanding your CPU**

Your processor

# **Intel Core i5-10505**

Physical CPU

# **1**

Physical cores

# **6**

Logical CPUs

# **12**

Your actual hardware configuration, with two hardware execution contexts per physical core.

Your CPU supports Intel Hyper-Threading, which is why Linux sees 12 logical CPUs even though you have six physical cores.

This means Linux can schedule up to 12 software threads for simultaneous execution, although those threads share physical core resources in pairs.

### **Important information from your output**

|Property|Your machine|Meaning|
|---|---|---|
|Architecture|x86_64|64-bit processor architecture|
|Socket(s)|1|One physical CPU package|
|Core(s) per socket|6|Six physical cores|
|Thread(s) per core|2|Two hardware threads per core|
|CPU(s)|12|Twelve logical CPUs|
|Online CPU list|0–11|All twelve logical CPUs are online|
|CPU max MHz|4600|Maximum reported frequency of 4.6 GHz|
|CPU min MHz|800|Minimum reported frequency of 0.8 GHz|
|NUMA nodes|1|A single NUMA memory locality domain|

You don't need to understand the CPU flags, virtualization features or vulnerability mitigations right now.

## **2. Find which logical CPUs belong to which physical cores**

Run:

```
lscpu -e=CPU,CORE,SOCKET,ONLINE
```

This will show the actual mapping between your logical CPUs and physical cores.

You can also execute:

```
cat /sys/devices/system/cpu/cpu0/topology/thread_siblings_list
```

This tells you which logical CPUs share the physical core containing CPU 0.

Remember that logical CPU 0 and CPU 1 do not necessarily belong to the same physical core. We need the actual mapping to determine that.

## **3. What does CPU utilization mean on your machine?**

Because you have 12 logical CPUs, your maximum aggregate process CPU utilization in the default `top` display mode is theoretically 1200%.

**Your machine's CPU utilization simulator**

Fully occupied logical CPUs

**1** **/ 12**

0
6
12
CPU 0

**100****%**

CPU 1

**0****%**

CPU 2

**0****%**

CPU 3

**0****%**

CPU 4

**0****%**

CPU 5

**0****%**

CPU 6

**0****%**

CPU 7

**0****%**

CPU 8

**0****%**

CPU 9

**0****%**

CPU 10

**0****%**

CPU 11

**0****%**

Process CPU usage

# **100****%**

Overall CPU utilization

# **8.33****%**

Assumes one process accounts for all the illustrated CPU work, with no other workloads.

This means that if your Node.js application is performing heavy computation on its main JavaScript thread and fully occupies one logical CPU, it could become unresponsive while the overall machine CPU utilization is only approximately **8.33%**.

Keep this in mind. We will reproduce this problem using an actual Node.js HTTP server later.

# **Bonus practical lesson: CPU affinity**

Before moving to concurrency and parallelism, I want to introduce one small but useful Linux concept.

By default, Linux decides which logical CPU should execute a thread. However, we can restrict a process to specific logical CPUs.

This is called **CPU affinity**.

### **Step 1: Start a CPU-intensive process restricted to CPU 0**

```
taskset -c 0 timeout 60s yes > /dev/null &
BUSY_PID=$!
```

Here:

- `taskset -c 0` restricts execution to logical CPU 0.
    
- `timeout 60s` automatically stops the workload after 60 seconds.
    
- `yes > /dev/null` continuously performs work.
    

### **Step 2: Monitor your CPUs**

```
top
```

Once inside `top`, press `1` on your keyboard.

This displays individual logical CPU utilization instead of the combined utilization.

You should see CPU 0 heavily utilized while the other CPUs remain available for other work.

**Expected CPU utilization**

Illustrative output, excluding your existing applications.

CPU 0

100%

CPU 1

0%

CPU 2

0%

CPU 3

0%

CPU 4

0%

CPU 5

0%

CPU 6

0%

CPU 7

0%

CPU 8

0%

CPU 9

0%

CPU 10

0%

CPU 11

0%

Press `q` to exit. The test workload will stop automatically after 60 seconds.

### **Why is this useful for a backend developer?**

CPU affinity helps us conduct controlled experiments. For example, we can restrict a Node.js or Java application to one logical CPU and observe how multiple threads behave when they must compete for the same execution resource.

It is also useful for understanding CPU allocation in containers, virtual machines and production servers. However, manually setting CPU affinity is not something you normally need to do for every backend application.

## **Where are we now?**

Phase 1 — Linux fundamentals

Completed

Phase 2 — Processes and threads

Completed

Phase 3 — CPU and execution concepts

In progress

Phase 4 — Node.js and Java internals

Upcoming

Phase 5 — Practical backend implementation

Upcoming

We have covered enough CPU architecture for our purposes. There is no need to study processor architecture deeply right now.

Our next lesson will be **Concurrency vs Parallelism**, followed by blocking and non-blocking execution. These are arguably some of the most important concepts for understanding modern backend development, especially Node.js and Java.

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

Yes, you're right. We were starting to go down a rabbit hole. The last two lessons introduced more operating system and hardware details than you actually need as a Java and Node.js backend developer.

I should have connected the concepts to backend implementation much earlier instead of introducing CPU affinity, NUMA, memory mappings and hardware architecture.

Your goal is not to become a Linux kernel developer. Your goal is to become a backend developer who understands what is happening underneath their application and can make better engineering decisions.

## **1. What we have learned that is actually useful**

|Concept|Importance for backend development|
|---|---|
|Process and PID|High|
|Parent and child processes|Medium|
|Threads and shared memory|Very high|
|Stack and heap|High|
|Race conditions|Very high|
|CPU cores|High|
|Context switching|Medium|
|Sleeping vs running threads|High|
|CPU affinity|Low|
|Hardware architecture|Low|
|Virtual memory address mappings|Low|
|NUMA|Low for now|

You already have sufficient Linux knowledge to move forward. We can return to advanced Linux concepts when we encounter a real problem that requires them.

## **2. Let's restructure our roadmap**

**Phase 1 — Processes and Linux fundamentals**

Completed

**Phase 2 — Threads, memory and scheduling**

Completed

**Phase 3 — Understanding application execution**

Current phase

Concurrency vs parallelism

Blocking vs non-blocking

CPU-bound vs I/O-bound

Synchronous vs asynchronous

**Phase 4 — Node.js internals**

Upcoming

Event loop and async/await

Libuv thread pool

Worker threads

Handling concurrent HTTP requests

**Phase 5 — Java internals**

Upcoming

Java threads and executors

Thread pools

CompletableFuture

Virtual threads

Spring Boot request handling

**Phase 6 — Real backend engineering**

Upcoming

Database connection pools

Race conditions and synchronization

Transactions and atomicity

Deadlocks

Performance and scalability

Production debugging

## **3. How we will learn from now on**

Every lesson will follow five simple steps:

1. **Problem:** What real backend problem are we trying to understand?
    
2. **Concept:** The minimum theory needed to understand it.
    
3. **Practical:** A small working code example.
    
4. **Connection:** How Java and Node.js approach the problem.
    
5. **Takeaway:** What you should remember as a developer.
    

No unnecessary theory, no lengthy terminal experiments without a purpose, and no memorizing implementation details that you rarely need.

## **4. The kind of questions I want you to eventually answer**

Imagine you have a Node.js or Spring Boot backend with these endpoints:

```
GET  /transactions
POST /receipts
GET  /reports
POST /payments
```

You should eventually be able to explain:

|Problem|Concept you will use|
|---|---|
|1,000 users request transactions simultaneously|Concurrency|
|Report generation freezes other APIs|CPU-bound operations|
|Database queries take too long|I/O and connection pooling|
|Duplicate transactions are created|Race conditions and idempotency|
|Spring Boot runs out of available threads|Thread pool exhaustion|
|Node.js becomes unresponsive|Event loop blocking|
|Two requests update the same record|Atomicity and database transactions|
|Increasing server resources doesn't improve performance|Bottleneck identification|

These are the things that provide actual ROI for your career.

## **5. One principle we will follow**

**Learn the abstraction first. Learn its internals when the abstraction is no longer sufficient to explain a problem.**

For example, you don't need to understand binary arithmetic to understand Node.js concurrency. But you do need to understand threads, CPU execution and waiting for I/O.

Similarly, you don't need to understand the entire JVM to use Java effectively. But understanding thread pools and shared mutable state can make you a significantly better Java developer.

We will go deeper only when doing so helps you understand something useful.

Our next lesson will be **Concurrency vs Parallelism**, using actual backend requests and small code examples rather than Linux hardware details.

We are done with standalone Linux theory for now. From here onward, Linux will support our backend learning, rather than being the primary subject.

Roadmap
## **Our learning roadmap**

1

**Phase 1 — Linux fundamentals**

Program vs process

Process ID (PID)

Parent and child processes

Process memory and lifecycle

2

**Phase 2 — Threads**

What is a thread?

Single-threaded vs multithreaded processes

Shared and independent memory

Context switching

3

**Phase 3 — Execution concepts**

CPU cores

Concurrency vs parallelism

Blocking vs non-blocking

I/O-bound vs CPU-bound tasks

4

**Phase 4 — Backend programming**

Node.js event loop

Libuv and thread pool

Node.js worker threads

Java threads and thread pools

Java vs Node.js request handling

5

**Phase 5 — Practical backend scenarios**

Handling concurrent API requests

Database connections

Race conditions and deadlocks

Scaling backend applications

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

# Copied from chatgpt ? 
# **Linux file management for backend developers**

As a backend developer, understanding Linux file management means going beyond commands like `ls`, `cd`, `mkdir`, and `rm`. You should understand how Linux stores files internally, how processes interact with files, how file descriptors work, how databases persist data, and how to troubleshoot storage-related problems in production.

I'll focus on Linux internals, practical commands, Node.js examples, databases, and production scenarios, excluding file permissions.

## **1. Linux filesystem hierarchy**

Linux organizes everything under a single root directory `/`. Unlike Windows, separate drives can be mounted within the same directory tree.

|Directory|Purpose|Backend use case|
|---|---|---|
|`/etc`|System configurations|Nginx, database configurations|
|`/var/log`|Log files|Debugging production errors|
|`/var/lib`|Persistent application data|PostgreSQL, MongoDB, Docker|
|`/var/cache`|Cached data|Application caches|
|`/tmp`|Temporary storage|File uploads, intermediate processing|
|`/var/tmp`|Longer-lived temporary storage|Temporary processing across reboots|
|`/proc`|Virtual process filesystem|Debugging running applications|
|`/sys`|Kernel and device interfaces|Hardware and system monitoring|
|`/dev`|Device and special files|Disks, null devices, random data|
|`/opt`|Additional software|Third-party applications|
|`/srv`|Service-related data|Hosted application data|
|`/mnt`|Mount points|External storage|
|`/run`|Runtime data|PID files, sockets|

Useful commands:

```
ls -lah /
lsblk
findmnt
df -h
```

## **2. Inodes — one of the most important Linux concepts**

An **inode (index node)** is a filesystem data structure that stores metadata about a file or directory.

A filename is not the file itself. It is an entry in a directory that references an inode.

Directory entry → Inode → Actual file contents (simplified model)

### **What does an inode store?**

- File type
    
- File size
    
- Owner and group IDs
    
- Access, modification and change timestamps
    
- Number of hard links
    
- References or mappings to data blocks
    
- Other filesystem-specific metadata
    

An inode does not normally store the filename or full path.

### **How to check an inode**

```
ls -i
```

Example output:

```
10582 receipt.json
10583 users.json
10584 server.log
```

For detailed information:

```
stat receipt.json
```

Example:

```
File: receipt.json
Size: 4096
Blocks: 8
IO Block: 4096
Inode: 10582
Links: 1
Access: ...
Modify: ...
Change: ...
Birth: ...
```

An inode number is unique within its filesystem while allocated, not across the entire Linux system. It can also be reused after deletion.

### **Inode exhaustion**

This is an important production scenario.

Imagine your backend generates millions of small temporary files.

Disk space usage

## **25%**

Inode usage

## **100%**

75% of disk space remains, but no free inodes are available on an inode-limited filesystem.

Your backend could start throwing:

```
ENOSPC: no space left on device
```

Even though the disk has plenty of free storage.

Check disk usage:

```
df -h
```

Check inode usage:

```
df -i
```

Find directories consuming the most inodes using GNU `du`:

```
du --inodes -x /var | sort -nr | head -20
```

This is particularly relevant for applications that generate temporary uploads, cache files, extracted receipt images, session files and application logs.

## **3. Hard links vs symbolic links**

Linux supports two fundamentally different ways of referencing files.

**Hard links**

Both filenames reference the same inode and file contents.

**Symbolic links**

A symbolic link has its own inode and stores a target path.

### **Hard link**

```
echo "Hello backend" > original.txt

ln original.txt backup.txt

ls -li
```

Example:

```
10582 original.txt
10582 backup.txt
```

Both files have the same inode.

If you execute:

```
rm original.txt

cat backup.txt
```

You still get:

```
Hello backend
```

The actual data remains accessible through the other hard link.

### **Symbolic link (symlink)**

```
ln -s original.txt shortcut.txt
```

If `original.txt` is deleted, `shortcut.txt` becomes a dangling symbolic link.

|Feature|Hard link|Symbolic link|
|---|---|---|
|Inode|Same|Different|
|References|Inode|Target path|
|Cross filesystem|No|Yes|
|Can reference directory|Normally no|Yes|
|Works after original filename deletion|Yes|No, if target path disappears|
|Separate file contents|No|Stores target path|
|Command|`ln`|`ln -s`|

### **Backend use case: zero-downtime deployment**

```
/opt/backend/
├── releases/
│   ├── v1/
│   ├── v2/
│   └── v3/
└── current -> releases/v3/
```

You can atomically switch the `current` symlink on the same filesystem:

```
cd /opt/backend

ln -s releases/v2 current.next
mv -Tf current.next current
```

This allows quick deployment and rollback without copying the entire application. Running processes may still require a graceful restart or reload to use the new release.

## **4. Linux file types — everything is a file**

One of the fundamental philosophies of Linux is that many resources can be accessed through file-like interfaces.

Run:

```
ls -l
```

The first character represents the file type.

|Character|File type|Example|
|---|---|---|
|`-`|Regular file|JSON, image, source code|
|`d`|Directory|`/home`|
|`l`|Symbolic link|Application release link|
|`c`|Character device|`/dev/tty`|
|`b`|Block device|`/dev/sda`|
|`p`|Named pipe (FIFO)|Interprocess communication|
|`s`|Unix socket|Database socket|

### **Special files backend developers should know**

|File|Purpose|
|---|---|
|`/dev/null`|Discards everything written to it|
|`/dev/zero`|Produces zero bytes|
|`/dev/random`|Kernel-generated random data|
|`/dev/urandom`|Kernel-generated pseudorandom data|
|`/dev/stdin`|Standard input|
|`/dev/stdout`|Standard output|
|`/dev/stderr`|Standard error|
|`/dev/full`|Fails writes with a no-space error|

For example, you can use `/dev/full` to test how your backend handles a storage failure.

```
echo "Testing write" > /dev/full
```

Output:

```
No space left on device
```

This is useful for testing error-handling logic without actually filling your disk.

## **5. File descriptors (FDs)**

File descriptors are arguably as important as inodes for backend developers.

A **file descriptor is a non-negative integer that a process uses to reference an open file or another I/O resource.**

Whenever a backend opens a file, creates a socket or accepts a network connection, it normally uses a file descriptor.

Every process generally starts with three standard file descriptors:

|FD|Name|Purpose|
|---|---|---|
|`0`|stdin|Standard input|
|`1`|stdout|Standard output|
|`2`|stderr|Standard error|
|`3+`|Additional descriptors|Files, sockets, pipes, etc.|

A simplified file descriptor table belonging to one backend process.

### **Node.js example**

```
import fs from 'node:fs';

const fd = fs.openSync('server.log', 'a');

console.log(fd); // e.g. 18

try {
  fs.writeSync(fd, 'Server started\n');
} finally {
  fs.closeSync(fd);
}
```

The descriptor number is local to the process and can be reused after closing.

### **How to check open file descriptors**

Find your process ID:

```
pgrep -a node
```

Inspect the process:

```
ls -l /proc/<PID>/fd
```

Or:

```
lsof -p <PID>
```

Count open descriptors:

```
ls /proc/<PID>/fd | wc -l
```

Monitor continuously:

```
watch -n 1 'ls /proc/1234/fd | wc -l'
```

### **File descriptor exhaustion**

Every process has a limit on how many descriptors it can open.

```
ulimit -n
```

Check the limits of a running process:

```
cat /proc/<PID>/limits
```

Common errors:

```
EMFILE: too many open files
ENFILE: file table overflow
```

`EMFILE` indicates a per-process descriptor limit, whereas `ENFILE` indicates a system-wide open-file limit.

Common backend causes include unclosed file handles, leaking sockets, uncontrolled concurrent uploads, excessive database connections and unreleased streams.

A better Node.js implementation:

```
import { open } from 'node:fs/promises';

const file = await open('data.json', 'r');

try {
  const data = await file.readFile('utf8');
  console.log(data);
} finally {
  await file.close();
}
```

Simply increasing the descriptor limit does not fix a resource leak.

## **6. What actually happens when you delete a file?**

Deleting a file in Linux does not necessarily immediately delete its data.

The `rm` command normally uses the `unlink()` system call for regular files.

### **Production scenario**

Your application has a 20 GB log file.

You delete it:

```
rm server.log
```

But:

```
df -h
```

Still shows the same disk usage.

Why?

The application still holds an open file descriptor referencing the deleted file.

Find deleted but open files:

```
sudo lsof +L1
```

Example:

```
COMMAND  PID  FD  SIZE/OFF     NAME
node     1234 18w 21474836480  server.log (deleted)
```

The appropriate solution is to have the application reopen its log files or gracefully restart it.

Creating another file with the same filename will not fix the issue because the new file has a different inode.

**Key concept:** A file's storage is normally reclaimable when its hard-link count is zero and no processes retain references to it.

## **7. File timestamps — atime, mtime, ctime and btime**

Linux maintains several different timestamps.

```
stat receipt.json
```

|Timestamp|Meaning|Updated when|
|---|---|---|
|`atime`|Access time|File contents are accessed, depending on mount settings|
|`mtime`|Modification time|File contents are modified|
|`ctime`|Inode change time|File contents or inode metadata change|
|`btime`|Birth time|File is created, if supported|

**Important:** `ctime` does not mean creation time.

### **Practical commands**

Files modified within the last 24 hours:

```
find /var/log -type f -mtime -1
```

Files modified within the last 30 minutes:

```
find ./uploads -type f -mmin -30
```

Files whose metadata changed within the last day:

```
find ./uploads -type f -ctime -1
```

Sort by modification time:

```
ls -lt
```

Sort by inode change time:

```
ls -ltc
```

### **Backend use cases**

- Automatically cleaning old temporary files.
    
- Detecting recently changed configuration files.
    
- Incremental backups.
    
- Processing recently uploaded documents.
    
- Synchronizing files.
    

Do not rely on filesystem timestamps as the authoritative business-level `createdAt` or `updatedAt`. Store those values separately in your application database.

## **8. Disk blocks, file size and sparse files**

Filesystems allocate storage using blocks. A common filesystem block size is 4 KiB, although this varies.

### **File storage allocation simulator**

Actual file size (bytes)

Filesystem block size
1 KiB
4 KiB
8 KiB
Allocated blocks

# **2**

Allocated space

# **8,192** **B**

Used
Unused
Unused allocated space: 3,192 bytesSimplified model excluding metadata, compression, sparse allocation and filesystem optimizations.

### **Logical size vs physical size**

```
ls -lh file.txt
du -h file.txt
```

- `ls` shows the logical file size.
    
- `du` normally shows allocated disk usage.
    

These values can be dramatically different.

### **Sparse files**

A sparse file contains logical regions that have no physical blocks allocated. Reading these regions returns zero bytes.

Create a sparse file:

```
truncate -s 10G sparse.img
```

Check its size:

```
ls -lh sparse.img
du -h sparse.img
```

Possible output:

```
Logical size: 10 GB
Allocated disk space: 0 bytes
```

Sparse files are commonly used in virtual machine images, database files, disk images and pre-sized storage files.

Copying sparse files incorrectly can cause them to occupy their full logical size.

## **9. Understanding** `df` **vs** `du`

These are essential commands when investigating production storage problems.

|Command|What it measures|
|---|---|
|`df -h`|Filesystem-level space usage|
|`df -i`|Inode usage|
|`du -sh directory`|Allocated space used by a directory tree|
|`du --apparent-size`|Logical file sizes|
|`ls -lh`|Individual logical file sizes|
|`stat`|Detailed file metadata|
|`lsblk`|Block devices|
|`findmnt`|Mounted filesystems|

Find the largest directories:

```
du -xhd1 /var | sort -hr
```

Find large files:

```
find /var -xdev -type f -size +1G
```

Find the 20 largest files by logical size:

```
find /var -xdev -type f -printf '%s %p\n' \
  | sort -nr \
  | head -20
```

Why might `df` report much more usage than `du`?

- Deleted files are still open by processes.
    
- Filesystem metadata and reserved space.
    
- Data hidden beneath mount points.
    
- Filesystem snapshots.
    
- Files that `du` could not access.
    

When diagnosing storage issues, always compare both commands.

## **10. File lifecycle and Linux system calls**

Backend file operations eventually communicate with the operating system through system calls.

|System call|Purpose|
|---|---|
|`open()` / `openat()`|Open or create a file|
|`read()`|Read bytes|
|`write()`|Write bytes|
|`close()`|Release a file descriptor|
|`lseek()`|Change current file offset|
|`pread()`|Read at a specified offset|
|`pwrite()`|Write at a specified offset|
|`stat()`|Retrieve file metadata|
|`fstat()`|Retrieve metadata through an FD|
|`unlink()`|Remove a directory entry|
|`rename()`|Rename or move a file|
|`mkdir()`|Create a directory|
|`fsync()`|Synchronize data and metadata to storage|
|`fdatasync()`|Synchronize data and essential metadata|
|`mmap()`|Map file contents into process memory|
|`sendfile()`|Transfer data between descriptors in the kernel|
|`flock()`|Apply an advisory file lock|
|`truncate()`|Change file size|

### **Tracing a backend using** `strace`

```
strace -e trace=openat,read,write,close \
  node app.js
```

Inspect an already running process:

```
sudo strace -p <PID>
```

Track file-related operations:

```
sudo strace -f -e trace=%file -p <PID>
```

`strace` can help you identify why a backend cannot find a file, which configurations are being loaded, where files are being written and which system call is failing.

Be careful when tracing production services because tracing introduces overhead and may expose sensitive data.

## **11. File offsets and random access**

When a process opens a regular file, the associated open file description maintains a current position called the **file offset**.

Suppose a file contains:

File contents and byte positions
0

**H**

1

**E**

2

**L**

3

**L**

4

**O**

5

**W**

6

**O**

7

**R**

8

**L**

9

**D**

Reading five bytes from offset 5 returns WORLD.

### **Node.js example**

```
import { open } from 'node:fs/promises';

const file = await open('data.txt', 'r');

try {
  const buffer = Buffer.alloc(5);

  await file.read(buffer, 0, 5, 5);

  console.log(buffer.toString());
  // WORLD
} finally {
  await file.close();
}
```

### **Sequential vs random access**

|Sequential access|Random access|
|---|---|
|Reads data in order|Reads from specific positions|
|Log processing|Database queries|
|Video streaming|Database indexes|
|CSV processing|Partial file downloads|
|File copying|HTTP range requests|

Databases frequently access specific pages within large database files instead of reading the entire file.

## **12. Virtual File System (VFS)**

Linux supports many different filesystem implementations, but applications do not need to implement separate logic for each filesystem.

The **Virtual File System** provides a common abstraction.

Important VFS concepts:

|Object|Responsibility|
|---|---|
|Superblock|Represents a mounted filesystem and its information|
|Inode|Represents a filesystem object and its metadata|
|Dentry|Represents a directory entry and supports path lookup|
|File object|Represents an open file description|
|File descriptor|Process-level reference to an open resource|

When you open:

```
/var/lib/backend/data.json
```

Linux resolves the path component by component, using directory entries and inode information. Cached directory entries can avoid repeated filesystem lookups.

### **Common filesystem types**

|Filesystem|Common usage|
|---|---|
|ext4|General-purpose Linux servers|
|XFS|Large files and high-throughput storage|
|Btrfs|Copy-on-write storage and snapshots|
|ZFS|Storage pools, checksums and snapshots|
|tmpfs|Memory-backed temporary storage|
|NFS|Network-shared filesystems|
|OverlayFS|Layered container storage|
|procfs|Process and kernel information|

Inspect your filesystem:

```
df -Th
lsblk -f
findmnt
```

## **13. Page cache — why reading a file twice is faster**

Linux uses available RAM to cache file contents.

When an application reads a file for the first time, Linux may need to retrieve it from the storage device. Subsequent reads can be served directly from memory.

**First read (cache miss)**

Disk

Page cache

Application

**Subsequent read (cache hit)**

Disk bypassed

Page cache

Application

Check memory:

```
free -h
```

Example:

```
              total   used   free   buff/cache   available
Mem:           16Gi    4Gi    2Gi        10Gi         11Gi
```

This does not mean the backend is running out of memory. Linux can reclaim much of its cache when applications require memory.

Inspect cache statistics:

```
grep -E 'Cached|Buffers|Dirty|Writeback' /proc/meminfo
```

|Metric|Meaning|
|---|---|
|Cached|Cached file data and related memory|
|Buffers|Block-device buffer memory|
|Dirty|Modified pages awaiting storage write|
|Writeback|Pages currently being written back|

This is particularly important when working with PostgreSQL, MongoDB, Elasticsearch and file-heavy backend services.

## **14. Buffered writes, writeback and** `fsync()`

One of the most important concepts for database durability is that a successful `write()` does not necessarily mean data has reached persistent storage.

### **Node.js example**

```
import { open } from 'node:fs/promises';

const file = await open('transaction.json', 'w');

try {
  await file.writeFile(
    JSON.stringify({ amount: 500 })
  );

  await file.sync();
} finally {
  await file.close();
}
```

`file.sync()` invokes filesystem synchronization.

### **Important distinctions**

|Operation|Behavior|
|---|---|
|`write()`|Writes data, typically through the kernel cache|
|`close()`|Closes the file descriptor; does not guarantee durability|
|`fsync()`|Synchronizes file data and associated metadata|
|`fdatasync()`|Synchronizes file data and essential metadata|
|`sync`|Requests system-wide filesystem synchronization|

Calling `fsync()` after every small write can significantly reduce performance. Databases balance durability and performance using techniques such as group commits and write-ahead logging.

## **15. Atomic file operations**

An atomic operation appears to happen completely or not at all from the perspective of concurrent observers.

Imagine a backend maintaining a JSON configuration file.

A risky implementation:

```
await fs.writeFile(
  'config.json',
  JSON.stringify(newConfig)
);
```

If the application crashes during the write, the original file might be truncated or partially written.

A better approach is to write a temporary file and rename it.

### **Crash-resistant Node.js implementation**

```
import { open, rename, unlink } from 'node:fs/promises';
import { randomUUID } from 'node:crypto';
import { join } from 'node:path';

async function saveConfig(directory, config) {
  const target = join(directory, 'config.json');
  const temp = join(directory, `${randomUUID()}.tmp`);

  try {
    const file = await open(temp, 'wx');

    try {
      await file.writeFile(JSON.stringify(config));
      await file.sync();
    } finally {
      await file.close();
    }

    await rename(temp, target);

    const dir = await open(directory, 'r');

    try {
      await dir.sync();
    } finally {
      await dir.close();
    }
  } finally {
    await unlink(temp).catch(error => {
      if (error.code !== 'ENOENT') throw error;
    });
  }
}
```

The temporary file must be on the same filesystem for an atomic rename. Synchronizing the parent directory helps make the rename durable across a system crash.

Atomic replacement prevents readers from observing a partially written file. However, it does not prevent concurrent writers from overwriting each other's changes.

## **16. File locks and race conditions**

Consider two backend processes trying to update the same file.

A lost-update race condition.

Linux provides advisory file-locking mechanisms:

|Mechanism|Purpose|
|---|---|
|`flock()`|Whole-file advisory locking|
|`fcntl()`|Record or byte-range locking|
|Shared lock|Allows cooperating readers|
|Exclusive lock|Excludes other cooperating lock holders|

Example using the terminal:

```
flock -x /tmp/backend-job.lock \
  -c 'node process-receipts.js'
```

Useful for preventing multiple instances of a local background job from running simultaneously.

For distributed backend applications, consider database transactions, unique constraints, job queues or appropriately designed distributed locking instead of relying exclusively on local file locks.

### **TOCTOU race condition**

TOCTOU stands for **Time of Check to Time of Use**.

Avoid patterns like:

```
if (!fs.existsSync('receipt.json')) {
  fs.writeFileSync('receipt.json', data);
}
```

Another process could create the file between the existence check and write.

Instead:

```
await fs.writeFile('receipt.json', data, {
  flag: 'wx'
});
```

The exclusive-create flag fails if the file already exists, avoiding this particular race condition.

## **17. Streams and buffers**

A backend developer should understand the difference between loading an entire file into memory and processing it in chunks.

### **Reading an entire file**

```
const data = await fs.readFile('video.mp4');
```

If the video is 2 GB, your application may require approximately 2 GB just to hold that data, assuming the runtime allows the allocation.

### **Using streams**

```
import {
  createReadStream,
  createWriteStream
} from 'node:fs';

import { pipeline } from 'node:stream/promises';

await pipeline(
  createReadStream('large.csv'),
  createWriteStream('backup.csv')
);
```

### **Backend memory consumption simulator**

File size

**500** **MB**

Concurrent file requests

**10**

Loading entire files into memory

# **4.88** **GiB**

Streaming with 64 KiB of payload buffered per request

# **0.63** **MiB**

Illustrative payload-memory comparison. Actual stream memory includes additional buffers, runtime overhead and operating-system caching.

### **Backpressure**

Backpressure happens when the producer generates data faster than the consumer can process it.

For example:

- Disk reads at 500 MB/s.
    
- Client downloads at 5 MB/s.
    
- Without backpressure, pending data could accumulate in server memory.
    

Node.js `pipeline()` coordinates stream flow and error handling, helping prevent uncontrolled buffering.

Use streams for large uploads, downloads, CSV imports, report exports, image processing and transferring files to object storage.

## **18. File watching — inotify**

Linux provides **inotify**, a kernel mechanism that notifies applications when filesystem events occur.

Instead of continuously checking whether a file has changed, applications can subscribe to changes.

Common events:

|Event|Meaning|
|---|---|
|`IN_CREATE`|File created|
|`IN_MODIFY`|File contents modified|
|`IN_DELETE`|File deleted|
|`IN_MOVED_FROM`|File moved out|
|`IN_MOVED_TO`|File moved in|
|`IN_CLOSE_WRITE`|Writable file closed|
|`IN_ATTRIB`|Metadata changed|

### **Node.js example**

```
import { watch } from 'node:fs';

const watcher = watch('./uploads', (event, filename) => {
  console.log(event, filename);
});
```

Development tools and application reload systems such as Nodemon and Vite commonly use filesystem watching.

Inspect inotify limits:

```
cat /proc/sys/fs/inotify/max_user_watches

cat /proc/sys/fs/inotify/max_user_instances

cat /proc/sys/fs/inotify/max_queued_events
```

A development environment may encounter:

```
ENOSPC: System limit for number of file watchers reached
```

This is another example of an `ENOSPC` error that is not caused by full disk storage.

File watching is not a reliable replacement for a durable job queue. Events can be lost, coalesced or behave differently on network filesystems.

## **19. Memory-mapped files — mmap**

`mmap()` maps a file into a process's virtual address space.

Instead of explicitly calling `read()` whenever data is needed, the process accesses mapped memory addresses.

Important characteristics:

- File pages can be loaded on demand.
    
- Processes can share mapped memory.
    
- Mapping does not necessarily load the entire file into RAM immediately.
    
- Shared mappings can modify underlying file contents.
    
- Private mappings use copy-on-write behavior for modifications.
    

Common use cases include database engines, search indexes, large datasets, shared libraries and interprocess communication.

Inspect mappings of a running process:

```
cat /proc/<PID>/maps
```

Detailed memory information:

```
cat /proc/<PID>/smaps
```

## **20. Pipes, named pipes and Unix sockets**

Linux provides file-like mechanisms for interprocess communication (IPC).

### **Anonymous pipes**

```
cat server.log | grep ERROR | wc -l
```

catProducer

grepFilter

wcConsumer

Each process sends output to the next process without creating an intermediate regular file.

### **Named pipes (FIFO)**

Create a named pipe:

```
mkfifo backend-pipe
```

Terminal 1:

```
cat backend-pipe
```

Terminal 2:

```
echo "Process receipt" > backend-pipe
```

The message appears in Terminal 1.

Named pipes support local interprocess communication without persisting the transmitted data as regular file contents.

### **Unix domain sockets**

Unix sockets enable communication between processes on the same machine.

Examples:

```
/var/run/docker.sock
/run/postgresql/.s.PGSQL.5432
/run/backend.sock
```

Inspect active Unix sockets:

```
ss -xl
```

Inspect listening TCP sockets:

```
ss -lntp
```

|Mechanism|Communication|
|---|---|
|Anonymous pipe|Usually related processes|
|Named pipe|Local processes|
|Unix socket|Local client-server communication|
|TCP socket|Local or remote network communication|
|Shared memory|Shared memory regions between processes|

Nginx can communicate with an application using Unix sockets instead of TCP ports when both are running on the same machine.

## **21. Linux mounts and storage devices**

Linux attaches filesystems to directories through a process called **mounting**.

Important commands:

```
lsblk -f
findmnt
mount
df -Th
cat /etc/fstab
```

### **Mount points can hide existing files**

Suppose `/uploads` already contains 10 GB of images. You then mount another filesystem at `/uploads`.

The original files are hidden beneath the mounted filesystem, but they still occupy storage on the original filesystem.

This can create confusing differences between `df` and `du`.

### **Moving files across filesystems**

Within the same filesystem, `mv` can generally rename a directory entry without copying file contents.

Across filesystems, `mv` generally needs to copy the contents and then remove the original.

This means moving a 20 GB file within the same filesystem may be nearly instantaneous, while moving it to another filesystem could take minutes.

Cross-filesystem moves are not atomic renames.

## **22. Docker filesystem and OverlayFS**

This is essential for backend developers deploying containerized applications.

Docker commonly uses layered storage, such as OverlayFS-based storage.

Image layers are read-only; the container adds a writable layer.

When a container modifies a file from a lower layer, OverlayFS may copy it into the writable layer. This is known as **copy-up**.

### **Why you should use volumes for databases**

|Storage|Lifecycle|
|---|---|
|Container writable layer|Removed when its container is removed|
|Docker named volume|Independent of container lifecycle|
|Bind mount|Uses an existing host directory|
|tmpfs mount|Temporary memory-backed storage|

Example:

```
services:
  database:
    image: postgres:17
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

Useful commands:

```
docker system df
docker volume ls
docker inspect <container>
docker volume inspect <volume>
```

Database storage and user-uploaded files should not depend on an ephemeral container writable layer.

## **23. Filesystem journaling and database WAL**

A journaling filesystem records certain changes in a journal to assist with recovery after unexpected shutdowns.

However, filesystem journaling does not automatically guarantee application-level consistency.

Databases implement their own mechanisms, such as **Write-Ahead Logging (WAL)**.

Simplified durable database commit sequence.

If a database crashes before updated data pages reach disk, it can recover committed changes from the WAL, assuming the relevant records were persisted.

|Filesystem journal|Database WAL|
|---|---|
|Filesystem-level recovery|Application-level recovery|
|Protects filesystem consistency|Protects database transaction consistency|
|Managed by filesystem|Managed by database engine|
|Does not understand business transactions|Understands database changes|

Related database storage concepts worth learning are B-trees, LSM trees, checkpoints, buffer pools, compaction, MVCC and recovery logs.

## **24. Log management and log rotation**

Backend applications can generate gigabytes of logs every day.

Instead of indefinitely writing into one file:

```
server.log
```

Logs can be rotated:

```
server.log
server.log.1
server.log.2.gz
server.log.3.gz
```

Linux commonly uses `logrotate`.

Example configuration:

```
/var/log/backend/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
}
```

This is an illustrative rotation policy; applications writing directly to files also need a mechanism to reopen rotated logs.

### `tail -f` **vs** `tail -F`

```
tail -f server.log
```

Normally follows the open file descriptor.

```
tail -F server.log
```

Follows the filename and retries if the file is replaced or temporarily unavailable.

`tail -F` is particularly useful when monitoring rotated application logs.

For systemd services:

```
journalctl -u backend.service -f
```

Check journal disk usage:

```
journalctl --disk-usage
```

In container environments, writing application logs to stdout and stderr and configuring a container logging driver is often preferable to maintaining log files inside containers.

## **25. Standard streams and redirection**

This is extremely useful when running scripts, cron jobs and background processes.

|Syntax|Purpose|
|---|---|
|`>`|Overwrite output file|
|`>>`|Append output|
|`2>`|Redirect standard error|
|`2>>`|Append standard error|
|`2>&1`|Redirect stderr to the current stdout|
|`&>`|Redirect stdout and stderr in Bash|
|`<`|Redirect input|
|`\\|`|Pipe output to another process|

Examples:

```
node app.js > output.log
```

```
node app.js > output.log 2> error.log
```

```
node app.js >> combined.log 2>&1
```

Discard unnecessary output:

```
node app.js > /dev/null 2>&1
```

View output while saving it:

```
node app.js 2>&1 | tee -a server.log
```

Redirection order matters.

```
command > output.log 2>&1
```

Is not equivalent to:

```
command 2>&1 > output.log
```

The shell processes redirections from left to right.

## **26. Temporary file management**

Backend applications frequently generate temporary files for uploads, OCR processing, PDF generation, image compression and CSV exports.

Never rely on predictable temporary filenames:

```
const path = '/tmp/upload.jpg';
```

Concurrent requests could overwrite each other's files.

Use isolated temporary directories.

```
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const directory = await mkdtemp(
  join(tmpdir(), 'receipt-')
);

try {
  const filePath = join(directory, 'receipt.jpg');

  // Process the uploaded receipt.
} finally {
  await rm(directory, {
    recursive: true,
    force: true
  });
}
```

Find temporary files older than seven days:

```
find /tmp/my-backend -type f -mtime +7
```

After verifying the results, controlled cleanup could be performed with:

```
find /tmp/my-backend -type f -mtime +7 -delete
```

Avoid indiscriminate deletion from shared temporary directories.

A robust backend should handle temporary file cleanup after successful processing, failed processing, request cancellation and unexpected process termination.

## **27. Backend file uploads and storage architecture**

For an application such as Nimbus Receipts, where users upload receipt images, understanding the difference between filesystem storage, database storage and object storage is valuable.

A suggested database record for a stored file:

```
{
  id: "file_uuid",
  userId: "customer_uuid",
  originalFilename: "receipt.jpg",
  objectKey: "receipts/uuid.jpg",
  mimeType: "image/jpeg",
  sizeBytes: 245760,
  checksum: "sha256_hash",
  status: "PROCESSED",
  createdAt: "2026-12-31T04:30:00Z"
}
```

|Storage type|Best suited for|
|---|---|
|Local filesystem|Temporary processing and local development|
|Database|Structured information and metadata|
|Object storage|Images, PDFs, attachments and backups|
|Network filesystem|Shared filesystem-based workloads|
|tmpfs|Small, temporary, latency-sensitive data|

Local storage becomes problematic when multiple backend instances are running behind a load balancer. An uploaded file stored on Server A may not be available to Server B.

For a receipt-processing architecture, shared object storage and independent processing workers are generally a better fit.

## **28. File integrity, hashing and deduplication**

A filename does not uniquely identify the contents of a file.

Use content hashes to verify integrity or identify identical file contents.

```
sha256sum receipt.jpg
```

Verify a stored checksum:

```
sha256sum -c checksums.txt
```

### **Node.js streaming hash**

```
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';

const hash = createHash('sha256');

for await (const chunk of createReadStream('receipt.jpg')) {
  hash.update(chunk);
}

console.log(hash.digest('hex'));
```

Common backend use cases:

- Detecting duplicate uploads.
    
- Verifying file integrity after transfer.
    
- Content-addressable storage.
    
- Identifying corrupted files.
    
- Generating cache keys.
    
- Backup verification.
    

For receipt matching, distinguish between **file-level duplication** and **business-level duplication**.

Two images of the same receipt can have completely different SHA-256 hashes because of different lighting, cropping, compression or camera angles. Business-level matching therefore needs extracted information such as merchant, amount and purchase date.

## **29. Filesystem errors every backend developer should know**

Linux errors are commonly exposed by backend runtimes as error codes.

|Error code|Meaning|Common cause|
|---|---|---|
|`ENOENT`|No such file or directory|Invalid path or deleted file|
|`EEXIST`|File already exists|Duplicate exclusive creation|
|`ENOSPC`|No space left|Disk, inodes or certain kernel limits exhausted|
|`EMFILE`|Too many open files|Per-process descriptor limit|
|`ENFILE`|System file table exhausted|System-wide open-file limit|
|`EISDIR`|Is a directory|Reading a directory as a regular file|
|`ENOTDIR`|Not a directory|Invalid path component|
|`ENOTEMPTY`|Directory not empty|Removing a populated directory|
|`EXDEV`|Cross-device link|Renaming across filesystems|
|`EBUSY`|Device or resource busy|Busy mount or resource|
|`EIO`|Input/output error|Storage or filesystem failure|
|`EROFS`|Read-only filesystem|Read-only mount or storage issue|
|`ELOOP`|Too many symbolic links|Symlink loop|
|`ENAMETOOLONG`|Name or path too long|Filesystem path limits|
|`EPIPE`|Broken pipe|Consumer disconnected|
|`EDQUOT`|Disk quota exceeded|Storage quota reached|
|`ESTALE`|Stale file handle|Commonly associated with network filesystems|

### **Handling errors correctly**

```
try {
  await fs.writeFile('receipt.json', data);
} catch (error) {
  switch (error.code) {
    case 'ENOSPC':
      // Alert storage monitoring.
      break;

    case 'EMFILE':
      // Investigate open file descriptors.
      break;

    case 'EIO':
      // Investigate storage health.
      break;

    default:
      throw error;
  }

  throw error;
}
```

Avoid converting every filesystem error into a generic validation error. Different failures require different responses and operational actions.

## **30. Production disk and I/O monitoring**

Disk capacity and disk performance are separate concerns.

An application may have plenty of free storage but still perform poorly because its disk cannot handle the I/O workload.

|Metric|Meaning|
|---|---|
|IOPS|Input/output operations per second|
|Throughput|Data transferred per second|
|Latency|Time needed to complete an I/O operation|
|Queue depth|Outstanding I/O requests|
|Utilization|Time a device is actively handling I/O|
|I/O wait|CPU accounting time associated with waiting for I/O|

### **Monitoring commands**

```
iostat -xz 1
```

```
iotop
```

```
pidstat -d 1
```

```
vmstat 1
```

```
cat /proc/<PID>/io
```

Some of these commands require additional Linux packages.

### **Understanding** `/proc/PID/io`

|Field|Meaning|
|---|---|
|`rchar`|Bytes returned through read-like calls|
|`wchar`|Bytes passed through write-like calls|
|`syscr`|Number of read-like system calls|
|`syscw`|Number of write-like system calls|
|`read_bytes`|Bytes actually fetched from the storage layer|
|`write_bytes`|Bytes caused or expected to be written to storage|

The differences between logical I/O and storage I/O help you understand caching behavior.

## **31. File management commands cheat sheet**

These are the commands I would expect a strong Linux-based backend developer to be familiar with.

|Command|Purpose|
|---|---|
|`stat file`|Inspect inode and metadata|
|`ls -li`|Display inode numbers|
|`df -h`|Check disk capacity|
|`df -i`|Check inode capacity|
|`du -sh directory`|Check directory storage usage|
|`find`|Search using filesystem attributes|
|`lsof`|Inspect open files and sockets|
|`lsof +L1`|Find deleted but open files|
|`file filename`|Detect file type from contents|
|`readlink -f path`|Resolve symbolic links|
|`realpath path`|Resolve canonical path|
|`namei -l path`|Inspect individual path components|
|`lsblk`|List storage devices|
|`findmnt`|Inspect filesystem mounts|
|`strace`|Trace system calls|
|`iostat`|Monitor disk performance|
|`iotop`|Inspect process I/O|
|`inotifywait`|Monitor filesystem events|
|`flock`|Coordinate local file locking|
|`truncate`|Change logical file size|
|`fallocate`|Reserve file space|
|`sync`|Synchronize filesystem writes|
|`sha256sum`|Calculate file checksum|
|`cmp`|Compare file contents byte by byte|
|`diff`|Compare text contents|
|`rsync`|Synchronize files|
|`tar`|Archive files|
|`mktemp`|Create unique temporary files|
|`xxd`|Examine binary file contents|
|`tail -F`|Monitor changing and rotated files|
|`fuser`|Identify processes using a file or filesystem|
|`getconf PAGE_SIZE`|Check memory page size|

## **32. Production troubleshooting scenarios**

These are also excellent backend engineering interview questions.

|Problem|Concept to investigate|Command or solution|
|---|---|---|
|Disk has free space but file creation fails|Inode exhaustion|`df -i`|
|Deleted 20 GB log but disk is still full|Open deleted file|`lsof +L1`|
|Backend fails after running for several days|FD leak|`lsof -p PID`|
|Uploading large files crashes Node.js|Memory buffering|Streams and backpressure|
|JSON file becomes corrupted after a crash|Non-atomic write|Temporary file + rename|
|Data disappears after sudden power loss|Write durability|`fsync()`|
|Two workers process the same job|Race condition|Locking or job queue|
|Docker database data disappears after container removal|Ephemeral storage|Persistent volumes|
|File watcher stops working|Inotify limits|`/proc/sys/fs/inotify/`|
|Files appear missing after attaching a disk|Hidden mount-point data|`findmnt`|
|`df` and `du` report different usage|Filesystem accounting|Inspect mounts and deleted files|
|Disk has capacity but API response is slow|I/O bottleneck|`iostat -xz 1`|
|A file move fails with `EXDEV`|Cross-filesystem rename|Controlled copy and removal|
|Duplicate receipt images are uploaded|Content duplication|SHA-256 checksum|
|File exists but another API instance cannot access it|Local storage isolation|Shared object storage|
|Database recovers after a crash|Transaction durability|WAL and checkpoints|

## **33. Recommended learning roadmap**

I would learn these topics in the following order rather than trying to memorize all of them at once.

### **Linux backend engineering checklist**

0/25

**Level 1 — Filesystem fundamentals**

Inodes and directory entries
Hard links and symbolic links
File types
File timestamps
Disk blocks and sparse files
df vs du

**Level 2 — Backend process internals**

File descriptors
File lifecycle and unlink
Linux system calls
File offsets
/proc filesystem
Pipes and Unix sockets

**Level 3 — Performance and reliability**

Page cache
Buffered I/O and fsync
Atomic file operations
File locking and race conditions
Streams and backpressure
Memory-mapped files

**Level 4 — Production engineering**

Mount points and filesystems
Docker OverlayFS and volumes
Database WAL and journaling
Log rotation
Inotify and file watchers
Disk and I/O monitoring
Object storage architecture
Reset progress

## **34. Practical Linux experiments**

Perform these experiments inside a dedicated test directory rather than on production files.

```
mkdir -p ~/linux-file-lab
cd ~/linux-file-lab
```

|Experiment|What you will learn|
|---|---|
|Create hard links and delete the original filename|Inode reference counting|
|Create a symbolic link and delete its target|Path resolution|
|Open a file in Node.js and delete it from another terminal|Open file lifecycle|
|Create a 10 GB sparse file using `truncate`|Logical vs physical size|
|Read a large file twice|Page cache behavior|
|Compare `readFile()` with streams|Application memory consumption|
|Run a Node.js script through `strace`|Kernel interactions|
|Monitor `/proc/PID/fd` while opening and closing files|Descriptor lifecycle|
|Run two processes updating one JSON file|Race conditions|
|Write to `/dev/full`|Storage error handling|
|Watch a directory using `fs.watch()`|Filesystem events|
|Create two files with identical contents and hash them|Content-based identification|

## **The most important mental model**

If you understand the following architecture thoroughly, many Linux and backend storage concepts become much easier to reason about.

Simplified conceptual view of the Linux buffered regular-file I/O stack. Direct I/O, network filesystems and special files can follow different paths.

### **Recommended reference material**

Linux provides excellent documentation directly through its manual pages. You can access these without leaving your terminal.

```
man 7 inode
man 7 path_resolution
man 2 open
man 2 read
man 2 write
man 2 unlink
man 2 rename
man 2 fsync
man 2 mmap
man 2 flock
man 7 inotify
man 7 pipe
man 7 unix
man 5 proc
```

The numbers indicate manual sections: section 1 contains user commands, section 2 contains system calls, section 5 contains file formats, and section 7 contains system overviews.

**My recommendation for a backend developer:** prioritize inodes, file descriptors, page cache, atomic writes, file synchronization, file locking, streams, filesystem mounts and database durability. These concepts will help you understand not only Linux file management but also how Node.js, databases, Docker, web servers and distributed backend applications work internally.