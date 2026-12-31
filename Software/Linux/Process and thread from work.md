# **Lesson 5: CPU cores and Linux scheduling**

## **1. How many things can your CPU actually execute?**

First, let's inspect your actual machine.

Run:

```
lscpu
```

You will see many details, but for now, focus on these:

```
CPU(s):                  8
Thread(s) per core:      2
Core(s) per socket:      4
Socket(s):               1
```

This is an example, not necessarily your machine's configuration.

|Property|Meaning|
|---|---|
|Socket|Physical CPU package|
|Core|Physical processing unit inside a CPU|
|Thread(s) per core|Hardware execution contexts per physical core|
|CPU(s)|Logical CPUs visible to Linux|

Example: 1 physical CPU, 4 physical cores and 8 logical CPUs. CPU numbering is illustrative.

**Important distinction:** Hardware threads and software threads are different things.

A hardware thread is an execution context provided by the CPU. A software thread is an execution unit created and managed by the operating system.

Linux schedules software threads onto logical CPUs.

Two logical CPUs belonging to the same physical core share some hardware resources, so eight logical CPUs are not necessarily as powerful as eight physical cores.

You can also run:

```
nproc
```

This shows the number of processing units available to your current process.

## **2. The interesting question**

Suppose your machine has eight logical CPUs.

Now run:

```
ps -eL --no-headers | wc -l
```

This counts the threads visible to `ps` across your system.

Imagine you get:

```
1450
```

Now think about this.

You have only eight logical CPUs, but you have 1,450 software threads.

**How is Linux managing all of them?**

The answer is the **Linux scheduler**.

Not all threads need the CPU simultaneously. Many are waiting for something, while others are ready to execute.

The scheduler decides which runnable threads get CPU time.

## **3. What is context switching?**

Suppose we have one logical CPU and three runnable threads.

- Thread A: Node.js
    
- Thread B: Chrome
    
- Thread C: Java
    

The CPU cannot execute all three software threads simultaneously on that one logical CPU.

Instead, Linux can switch between them.

**CPU scheduling simulation**

Step 7/9
One logical CPU

# **Node.js**

Currently executing

**Node.js**

Running

**Chrome**

Runnable

**Java**

Runnable

CPU execution timeline

N

C

J

N

C

J

N

C

J

Linux switches from Java to Node.js.

PreviousNext step
Simplified scheduling example. Real Linux scheduling does not necessarily follow this fixed order.

When Linux switches from one thread to another, it saves the outgoing thread's execution state and restores the incoming thread's execution state.

This is called a **context switch**.

Remember from our previous lesson that each thread has its own CPU register state and stack?

Now you understand why.

Linux needs to remember where a thread stopped so that it can resume execution later without starting from the beginning.

## **4. Not every thread needs the CPU**

This is probably the most important concept in today's lesson for a backend developer.

Consider the following operations:

|Operation|Does it need continuous CPU execution?|
|---|---|
|Calculating prime numbers|Yes|
|Resizing an image|Yes, during computation|
|Waiting for a database response|No|
|Waiting for an external API response|No|
|Waiting for a timer|No|
|Encrypting data|Yes, during computation|

A thread that is waiting for something generally doesn't need to keep executing on the CPU.

Linux can schedule another runnable thread instead.

This leads us to **thread states**.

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

We are way deep in rabbit role It seems like. Am I right ? lately in last two prompt, I do find it difficult. I am backend developer working in java and Node ok. so do think about that. knowing about binary might help but it is just cognitive overload and not enough ROI. but if it helps me to understand something. then do care about me ok.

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

pls lets move now again. we have lot to cover.

# **Lesson 6: Concurrency vs Parallelism**

Phase 3 — Understanding application execution

Let's keep this practical. Today, we want to understand how a backend server can handle multiple requests simultaneously without necessarily having multiple threads executing application code.

## **1. Concurrency**

Concurrency means making progress on multiple tasks during overlapping periods of time.

Imagine you have two API requests:

```
Request A: GET /transactions
Request B: GET /customers
```

Request A needs to fetch data from a database, which takes three seconds.

Instead of doing nothing for three seconds, the application starts processing Request B.

When the database response for Request A arrives, the application continues processing it.

■ Request A■ Request BDashed = waiting

Both requests are in progress, but the application thread executes only one piece of work at a time.

**Concurrency does not necessarily require multiple threads.**

## **2. Parallelism**

Parallelism means executing multiple tasks at the same instant.

Imagine two requests:

```
Request A: Generate a PDF report
Request B: Resize an uploaded image
```

Both require computation. If we have two threads running on separate CPU cores, both tasks can execute simultaneously.

|Concurrency|Parallelism|
|---|---|
|Multiple tasks in progress|Multiple tasks executing simultaneously|
|Can work with one thread|Requires multiple execution resources|
|Useful for handling many requests|Useful for heavy computation|
|Example: asynchronous database queries|Example: parallel image processing|

An application can support both concurrency and parallelism.

## **3. Practical: Concurrency in Node.js**

Create a file named `concurrency.js`.

```
function fetchData(name) {
    return new Promise(resolve => {
        setTimeout(() => {
            console.log(`${name} completed`);
            resolve();
        }, 3000);
    });
}

async function main() {
    console.time("Total");

    await fetchData("Request A");
    await fetchData("Request B");

    console.timeEnd("Total");
}

main();
```

Run:

```
node concurrency.js
```

Expected output:

```
Request A completed
Request B completed
Total: 6.005s
```

Here, we wait for Request A to complete before starting Request B.

Now replace these two lines:

```
await fetchData("Request A");
await fetchData("Request B");
```

With:

```
await Promise.all([
    fetchData("Request A"),
    fetchData("Request B")
]);
```

Run it again.

```
Request A completed
Request B completed
Total: 3.003s
```

We reduced the total time from six seconds to approximately three seconds.

**Sequential vs concurrent execution**

The bars represent elapsed task duration, not continuous CPU execution.

### **Did we create any additional JavaScript threads?**

No.

Both timers are pending concurrently, and their callbacks execute on the same main JavaScript thread.

`Promise.all()` does not create threads.

This example uses timers to simulate waiting for external operations, such as database queries or API calls.

## **4. How does this help you in real backend development?**

Suppose you are building a dashboard API.

```
async function getDashboard(userId) {
    const transactions = await getTransactions(userId);
    const categories = await getCategories(userId);
    const profile = await getProfile(userId);

    return { transactions, categories, profile };
}
```

Assume these operations are independent.

|Database operation|Duration|
|---|---|
|Get transactions|500 ms|
|Get categories|300 ms|
|Get profile|200 ms|
|Total|1,000 ms|

You could instead write:

```
async function getDashboard(userId) {
    const [transactions, categories, profile] =
        await Promise.all([
            getTransactions(userId),
            getCategories(userId),
            getProfile(userId)
        ]);

    return { transactions, categories, profile };
}
```

**API response time simulator**

Adjust the duration of each independent database operation.
Transactions

**500** **ms**

Categories

**300** **ms**

Profile

**200** **ms**

Sequential execution

500ms

300ms

200ms

Concurrent execution

500ms

300ms

200ms

Sequential

# **1000** **ms**

Concurrent

# **500** **ms**

Time saved

# **50****%**

Idealized timings assuming sufficient database connections, independent operations and negligible overhead.

This is an actual performance improvement you can apply in backend development.

However, don't blindly use `Promise.all()` everywhere. Operations may depend on each other, and excessive concurrent queries can exhaust your database connection pool.

## **5. How would Java approach this?**

Java provides several ways to achieve concurrency. One of them is `CompletableFuture`.

```
CompletableFuture<String> taskA =
    CompletableFuture.supplyAsync(() -> fetchData("A"));

CompletableFuture<String> taskB =
    CompletableFuture.supplyAsync(() -> fetchData("B"));

CompletableFuture.allOf(taskA, taskB).join();
```

Unlike our Node.js timer example, `supplyAsync()` normally schedules tasks on a thread pool.

||Node.js|Java|
|---|---|---|
|Example|`Promise.all()`|`CompletableFuture.allOf()`|
|Additional application threads required|No|In this example, normally yes|
|Concurrent operations|Supported|Supported|
|Parallel computation|Requires additional execution mechanisms|Possible through multiple threads|

Don't worry about `CompletableFuture` internals yet. We will cover them separately.

## **6. Quick understanding check**

**1****.** **Can a single thread handle multiple ongoing asynchronous database requests?**

Yes
No

**2****.** **Does Promise.all() automatically create new threads?**

Yes
No

**3****.** **Two threads are executing calculations at the same instant on separate CPU cores. What is this?**

Only concurrency
Parallelism

**What you need to remember:**

Concurrency is about managing multiple tasks. Parallelism is about executing multiple tasks simultaneously. Asynchronous execution does not automatically mean multithreading.

**Next lesson — Blocking vs non-blocking and CPU-bound vs I/O-bound.**

We will build a small Node.js HTTP server with two endpoints and actually demonstrate how one request can freeze the entire server while another type of request doesn't.

That experiment will help you understand why Node.js and Java handle workloads differently, without needing any more Linux theory.

na na we are off, not it is backend heavy, wanted to learn process and thread but at last map where will it map to there. but. until now. what we covered and what is left tell me. that is it.

Understood. Our primary goal is to **learn processes and threads**, with Java and Node.js serving as practical connections at the end. We don't need to turn this into a complete backend development course.

Here is where we currently stand.

## **Phase 1 — Process fundamentals**

Completed

- Program vs process
    
- Process ID (PID)
    
- Parent Process ID (PPID)
    
- Parent and child processes
    
- Process hierarchy
    
- Process memory isolation
    
- Inspecting processes using Linux commands
    

## **Phase 2 — Thread fundamentals**

Completed

- What is a thread?
    
- Main thread and additional threads
    
- Single-threaded vs multithreaded processes
    
- Thread ID (TID/SPID)
    
- Shared memory between threads
    
- Stack and heap memory
    
- Individual thread execution state
    
- Introduction to race conditions
    
- Inspecting threads using Linux commands
    

## **Phase 3 — CPU and execution concepts**

Completed

- Physical cores vs logical CPUs
    
- Hardware threads vs software threads
    
- Linux scheduling
    
- Context switching
    
- Running, runnable and sleeping states
    
- CPU utilization
    
- Concurrency vs parallelism
    

## **Phase 4 — Thread behaviour and execution**

Next phase

CPU-bound vs I/O-bound tasks
Blocking vs non-blocking
Synchronous vs asynchronous
What happens when a thread waits for I/O?
Thread creation and termination
Thread pools — why reuse threads?

## **Phase 5 — Thread coordination and communication**

Remaining

- Race conditions in practice
    
- Thread safety
    
- Critical sections
    
- Mutex and locks
    
- Atomic operations
    
- Semaphores
    
- Deadlocks
    
- Inter-process communication (IPC)
    
- Process vs thread — when to use which?
    

## **Phase 6 — Connecting everything to Java and Node.js**

Final phase

|Node.js|Java|
|---|---|
|Main JavaScript thread|Main Java thread|
|Event loop|Java thread execution|
|Libuv thread pool|ExecutorService and thread pools|
|Worker threads|Platform threads|
|Child processes|Creating separate processes|
|Asynchronous I/O|Blocking and non-blocking I/O|
|SharedArrayBuffer|Shared objects and synchronization|
|Handling concurrent requests|Platform and virtual threads|

We will map the concepts we have learned to these technologies rather than studying each technology in its entirety.

## **Overall progress**

Process fundamentals

Completed

Thread fundamentals

Completed

CPU and execution

Completed

Thread behaviour

Next

Thread coordination

Pending

Java and Node.js mapping

Pending
Estimated curriculum progress

# **50%**

We have completed the foundational half of our revised roadmap. We don't need to go deeper into CPU architecture, binary, kernel internals or advanced memory management.

**Next lesson:** CPU-bound vs I/O-bound tasks, followed by blocking vs non-blocking execution — primarily from a process and thread perspective.

ok. next pls

# **Lesson 7 — CPU-bound vs I/O-bound tasks**

Phase 4 — Thread behaviour and execution · Lesson 1 of 6

Today, we will understand what a thread actually spends its time doing. This is a relatively simple concept, but it will help us understand blocking, thread pools and asynchronous execution later.

## **1. CPU-bound tasks**

A task is CPU-bound when its performance is primarily limited by the CPU's processing capacity.

Consider this code:

```
let sum = 0;

for (let i = 0; i < 1000000000; i++) {
    sum += i;
}
```

The thread needs CPU time to perform these calculations. It cannot simply go to sleep and expect the calculation to complete.

Examples include mathematical calculations, image processing, compression and encryption.

**CPU-bound thread**

The thread spends most of its execution time performing computation.

A faster CPU may help complete this task sooner.

## **2. I/O-bound tasks**

I/O stands for **Input/Output**.

A task is I/O-bound when its performance is primarily limited by waiting for input or output operations rather than computation.

Examples include reading files, fetching database records, calling external APIs and receiving network data.

Imagine a thread sends a request to a database and receives a response after three seconds.

The thread does not need to continuously execute instructions for those three seconds.

**I/O-bound thread**

Most of the elapsed time is spent waiting rather than executing instructions.

A faster CPU will not necessarily make this task significantly faster.

## **3. What happens to the thread while waiting?**

Remember our previous lesson about Linux thread states?

Suppose a thread performs a blocking network read and the requested data is not available yet.

During the sleeping period, Linux can schedule another thread on that CPU.

The sleeping thread still exists. It still has its stack, memory and execution state. It simply does not need CPU time until it wakes up.

**Waiting consumes elapsed time, but does not necessarily consume CPU time.**

## **4. Practical experiment in Linux**

We will use one new command today: `time`.

It measures how long a command takes and how much CPU time it consumes.

### **Experiment A — Waiting**

Run:

```
time sleep 5
```

Expected output:

```
real    0m5.002s
user    0m0.001s
sys     0m0.001s
```

|Field|Meaning|
|---|---|
|real|Total elapsed time|
|user|CPU time spent executing userspace code|
|sys|CPU time spent executing kernel code on behalf of the command|

The command took five seconds, but consumed almost no CPU time.

This simulates the waiting aspect of an I/O-bound task.

### **Experiment B — Computation**

Run:

```
time node -e 'let sum = 0; for(let i = 0; i < 1e9; i++) sum += i; console.log(sum)'
```

Example output:

```
499999999067109000

real    0m1.205s
user    0m1.180s
sys     0m0.020s
```

Your actual timings will differ.

Notice how much closer the CPU time is to the elapsed time.

**Comparing the two experiments**

Illustrative measurements

Experiment A — Waiting

Real time

5.00s

CPU time

0.002s

Experiment B — Computation

Real time

1.205s

CPU time

1.20s

This is a useful way to understand the difference between waiting and computation.

## **5. Why does this matter for threads?**

Imagine we have one logical CPU and two threads.

CPU-bound threadsI/O-bound threads
When Thread A waits for I/O, Thread B can use the CPU. Their waiting periods can overlap without requiring additional CPU cores.Simplified execution model.

This explains why an application can benefit from having more threads than CPU cores, especially when those threads spend considerable time waiting.

However, additional threads also consume memory and introduce scheduling overhead. We will revisit this when studying thread pools.

## **6. Brief connection to Java and Node.js**

We won't go into their internals yet.

|Task|Java|Node.js|
|---|---|---|
|Heavy calculation|Occupies the executing thread|Occupies the executing JavaScript thread|
|Database request|May block a thread with traditional JDBC|Typically uses asynchronous network I/O|
|Waiting for I/O|Other runnable threads can execute|Other JavaScript tasks can execute with asynchronous I/O|

Both runtimes face the same fundamental distinction between computation and waiting. They simply provide different ways of managing it.

## **7. Check your understanding**

**1****.** **A thread is waiting for a network response. Is this primarily CPU-bound or I/O-bound?**

CPU-bound
I/O-bound

**2****.** **Two CPU-bound threads share one logical CPU. Does creating a second thread double the CPU's processing capacity?**

Yes
No

**3****.** **A command takes 10 seconds but consumes only 0.02 seconds of CPU time. What was it most likely doing?**

Continuously calculating
Mostly waiting

**Remember just three things from today:**

- CPU-bound means spending most of the time computing.
    
- I/O-bound means spending most of the time waiting for input/output.
    
- A waiting thread can release the CPU without terminating.
    

**Next lesson:** Blocking vs non-blocking — what exactly happens to a thread when it encounters a waiting operation, and whether that same thread can do something else in the meantime.

# **Lesson 7 — CPU-bound vs I/O-bound tasks**

Phase 4 — Thread behaviour and execution · Lesson 1 of 6

Today, we will understand what a thread actually spends its time doing. This is a relatively simple concept, but it will help us understand blocking, thread pools and asynchronous execution later.

## **1. CPU-bound tasks**

A task is CPU-bound when its performance is primarily limited by the CPU's processing capacity.

Consider this code:

```
let sum = 0;

for (let i = 0; i < 1000000000; i++) {
    sum += i;
}
```

The thread needs CPU time to perform these calculations. It cannot simply go to sleep and expect the calculation to complete.

Examples include mathematical calculations, image processing, compression and encryption.

**CPU-bound thread**

The thread spends most of its execution time performing computation.

A faster CPU may help complete this task sooner.

## **2. I/O-bound tasks**

I/O stands for **Input/Output**.

A task is I/O-bound when its performance is primarily limited by waiting for input or output operations rather than computation.

Examples include reading files, fetching database records, calling external APIs and receiving network data.

Imagine a thread sends a request to a database and receives a response after three seconds.

The thread does not need to continuously execute instructions for those three seconds.

**I/O-bound thread**

Most of the elapsed time is spent waiting rather than executing instructions.

A faster CPU will not necessarily make this task significantly faster.

## **3. What happens to the thread while waiting?**

Remember our previous lesson about Linux thread states?

Suppose a thread performs a blocking network read and the requested data is not available yet.

During the sleeping period, Linux can schedule another thread on that CPU.

The sleeping thread still exists. It still has its stack, memory and execution state. It simply does not need CPU time until it wakes up.

**Waiting consumes elapsed time, but does not necessarily consume CPU time.**

## **4. Practical experiment in Linux**

We will use one new command today: `time`.

It measures how long a command takes and how much CPU time it consumes.

### **Experiment A — Waiting**

Run:

```
time sleep 5
```

Expected output:

```
real    0m5.002s
user    0m0.001s
sys     0m0.001s
```

|Field|Meaning|
|---|---|
|real|Total elapsed time|
|user|CPU time spent executing userspace code|
|sys|CPU time spent executing kernel code on behalf of the command|

The command took five seconds, but consumed almost no CPU time.

This simulates the waiting aspect of an I/O-bound task.

### **Experiment B — Computation**

Run:

```
time node -e 'let sum = 0; for(let i = 0; i < 1e9; i++) sum += i; console.log(sum)'
```

Example output:

```
499999999067109000

real    0m1.205s
user    0m1.180s
sys     0m0.020s
```

Your actual timings will differ.

Notice how much closer the CPU time is to the elapsed time.

**Comparing the two experiments**

Illustrative measurements

Experiment A — Waiting

Real time

5.00s

CPU time

0.002s

Experiment B — Computation

Real time

1.205s

CPU time

1.20s

This is a useful way to understand the difference between waiting and computation.

## **5. Why does this matter for threads?**

Imagine we have one logical CPU and two threads.

CPU-bound threadsI/O-bound threads
When Thread A waits for I/O, Thread B can use the CPU. Their waiting periods can overlap without requiring additional CPU cores.Simplified execution model.

This explains why an application can benefit from having more threads than CPU cores, especially when those threads spend considerable time waiting.

However, additional threads also consume memory and introduce scheduling overhead. We will revisit this when studying thread pools.

## **6. Brief connection to Java and Node.js**

We won't go into their internals yet.

|Task|Java|Node.js|
|---|---|---|
|Heavy calculation|Occupies the executing thread|Occupies the executing JavaScript thread|
|Database request|May block a thread with traditional JDBC|Typically uses asynchronous network I/O|
|Waiting for I/O|Other runnable threads can execute|Other JavaScript tasks can execute with asynchronous I/O|

Both runtimes face the same fundamental distinction between computation and waiting. They simply provide different ways of managing it.

## **7. Check your understanding**

**1****.** **A thread is waiting for a network response. Is this primarily CPU-bound or I/O-bound?**

CPU-bound
I/O-bound

**2****.** **Two CPU-bound threads share one logical CPU. Does creating a second thread double the CPU's processing capacity?**

Yes
No

**3****.** **A command takes 10 seconds but consumes only 0.02 seconds of CPU time. What was it most likely doing?**

Continuously calculating
Mostly waiting

**Remember just three things from today:**

- CPU-bound means spending most of the time computing.
    
- I/O-bound means spending most of the time waiting for input/output.
    
- A waiting thread can release the CPU without terminating.
    

**Next lesson:** Blocking vs non-blocking — what exactly happens to a thread when it encounters a waiting operation, and whether that same thread can do something else in the meantime.

# **Lesson 8 — Blocking vs non-blocking**

Phase 4 — Thread behaviour and execution · Lesson 2 of 6

In the previous lesson, we understood that a thread can either perform computation or wait for something.

Today, the question is: **When a thread requests something that is not immediately available, what happens to that thread?**

## **1. Blocking**

A blocking operation prevents the calling thread from continuing until the operation completes or returns.

Imagine a thread executing these instructions:

```
1. Send request to database
2. Receive response
3. Process another task
```

If receiving the response is a blocking operation, the thread cannot reach instruction 3 until instruction 2 returns.

But here is an important distinction:

**A blocked thread does not necessarily block the CPU or the entire process.**

Linux can put that thread to sleep and schedule another runnable thread, including another thread belonging to the same process.

## **2. Non-blocking**

A non-blocking operation returns without waiting for the requested resource to become available.

For example, a thread attempts to read data from a network socket. If the data is not available, the operation returns immediately with an indication that the thread should try again later.

The thread is now free to perform other work.

The thread doesn't have to remain blocked while waiting for the data.

## **3. Practical: Observe blocking in Linux**

Open two terminals.

**Terminal 1:**

```
sleep 30
```

Try entering another command. Your shell will not execute it until `sleep` finishes.

**Terminal 2:**

```
ps -C sleep -o pid,ppid,stat,wchan,comm
```

Example output:

```
  PID   PPID STAT WCHAN           COMMAND
85001   2101 S    hrtimer_nanosleep sleep
```

The `S` indicates that the thread is sleeping.

`WCHAN` indicates where in the kernel the thread is waiting. The exact value may differ on your machine.

Your shell is also waiting for its child process to finish.

Now try:

```
sleep 30 &
echo "I can continue working"
```

The message appears immediately.

Here, the shell doesn't wait for the child process to terminate before executing the next command.

Note that `sleep` itself is still blocking its own thread. The `&` simply allows the shell to continue without waiting for that child process.

## **4. Practical: Actual blocking and non-blocking I/O**

Let's use a small Python example because it exposes the operating system behaviour clearly, without requiring knowledge of Node.js or Java internals.

Create `blocking.py`:

```
import socket

reader, writer = socket.socketpair()

print("Waiting for data...", flush=True)

data = reader.recv(1024)

print("Received:", data)
print("Continuing execution")
```

Run:

```
python3 blocking.py
```

Output:

```
Waiting for data...
```

The program remains there because no data has been sent to the socket. The calling thread is blocked inside `recv()`.

Press `Ctrl+C` to stop it.

Now add this line before `recv()` and handle the unavailable data:

```
import socket

reader, writer = socket.socketpair()

reader.setblocking(False)

try:
    data = reader.recv(1024)
    print("Received:", data)
except BlockingIOError:
    print("No data available yet")

print("Continuing execution")
```

Run it again:

```
No data available yet
Continuing execution
```

Same socket operation, but different behaviour.

The thread doesn't wait when data is unavailable.

## **5. But how does the thread know when data becomes available?**

This is a natural question.

There are two common approaches:

- **Polling:** Repeatedly check whether data is available.
    
- **Event notification:** Ask the operating system to notify the application when data becomes available.
    

Constantly polling without waiting can waste CPU resources. Event notification allows applications to manage many pending I/O operations more efficiently.

Linux provides mechanisms such as `epoll` for monitoring I/O readiness.

You only need to recognize that name for now. We don't need to study its implementation.

## **6. Does blocking one thread block the entire process?**

**One process with a blocking operation**

Single-threadedMultithreaded
Process

Thread 1

Blocked — waiting for I/O

Thread 2

Available to execute

Thread 3

Available to execute

Thread 1 is blocked, but Threads 2 and 3 can continue executing independently.

This is one of the fundamental reasons multithreading is useful.

## **7. Brief connection to Java and Node.js**

In Java:

```
Thread.sleep(5000);
```

This suspends the calling thread for approximately five seconds. Other threads can continue executing.

In Node.js:

```
setTimeout(() => {
    console.log("Completed");
}, 5000);

console.log("Continuing");
```

The main JavaScript thread doesn't wait for the timer. It continues executing the next instruction.

These are examples of waiting behaviour, rather than actual network I/O. We will properly map these concepts to both runtimes in our final phase.

## **What you should remember**

|Blocking|Non-blocking|
|---|---|
|Calling thread must wait|Calling thread can continue|
|May put the thread to sleep|Returns without waiting for readiness|
|Other threads can still execute|Same thread can perform other work|
|Does not necessarily consume CPU while waiting|Does not necessarily require another thread|

**Blocking is a property of an operation from the perspective of the calling thread.**

It does not automatically mean that the entire process or CPU is blocked.

Phase 4 progress

CPU-bound vs I/O-bound

Blocking vs non-blocking

Synchronous vs asynchronous

How threads wait for I/O

Thread creation and termination

Thread pools

**Next lesson: Synchronous vs asynchronous.**

People frequently confuse synchronous with blocking and asynchronous with non-blocking. They are related concepts, but they are not identical. We will understand that distinction next.

# **Lesson 9 — Synchronous vs asynchronous**

Phase 4 — Thread behaviour and execution · Lesson 3 of 6

We already understand blocking and non-blocking. Today, we will understand how synchronous and asynchronous operations differ from them.

These terms are often used interchangeably, but they describe different aspects of execution.

## **1. Synchronous execution**

In synchronous execution, the caller obtains the result of an operation directly through the function call before proceeding.

Consider:

```
const result = readFile();
console.log(result);
console.log("Next task");
```

The function returns its result before the next instruction executes.

The caller receives the result as part of the original function call.

## **2. Asynchronous execution**

In asynchronous execution, an operation can be initiated now and its result delivered later.

The calling thread can continue executing other instructions without waiting for that result.

```
readFileAsync(result => {
    console.log(result);
});

console.log("Next task");
```

The result may be delivered through a callback, promise, future or another completion mechanism.

## **3. Blocking vs synchronous — what is the difference?**

This is the most important part of today's lesson.

**Blocking vs non-blocking:** Does the calling thread have to wait?

**Synchronous vs asynchronous:** How and when does the caller receive the operation's result?

Consider these four combinations.

|Combination|Example|
|---|---|
|Synchronous + blocking|Read a socket and wait until data arrives|
|Synchronous + non-blocking|Read a socket and immediately return available data or an unavailable indication|
|Asynchronous + non-blocking|Initiate an operation and handle its completion later|
|Asynchronous operation + blocking wait|Start a background task and then block while waiting for its result|

The fourth example is particularly interesting.

In Java:

```
Future<String> future = executor.submit(() -> fetchData());

// The task has been submitted asynchronously.

String result = future.get();
```

The task was submitted asynchronously, but `future.get()` blocks the calling thread if the result isn't ready.

Therefore, starting an asynchronous operation does not guarantee that the caller will never block.

## **4. Practical experiment**

Let's use Node.js to observe the difference without studying its internals yet.

### **Experiment A — Synchronous and blocking**

Create `sync.js`:

```
const fs = require("fs");

console.log("1. Start");

const data = fs.readFileSync("/etc/hosts", "utf8");

console.log("2. File received");

console.log("3. End");
```

Run:

```
node sync.js
```

Output:

```
1. Start
2. File received
3. End
```

The calling thread cannot execute the final `console.log()` until `readFileSync()` returns.

### **Experiment B — Asynchronous**

Create `async.js`:

```
const fs = require("fs");

console.log("1. Start");

fs.readFile("/etc/hosts", "utf8", (err, data) => {
    if (err) throw err;

    console.log("2. File received");
});

console.log("3. End");
```

Run:

```
node async.js
```

Output:

```
1. Start
3. End
2. File received
```

Notice the change in execution order.

**Execution simulator**

SynchronousAsynchronous

Print: 1. Start

Initiate readFile()

Print: 3. End

File operation completes

Print: 2. File received

Terminal output

1. Start

PreviousNext step

## **5. Does asynchronous execution require another thread?**

**Not necessarily.**

There are different ways to implement asynchronous operations.

**Approach A — Background thread**

Another thread performs the operation.

**Approach B — Operating system event notification**

No dedicated application thread is required to wait for each operation.

Both approaches can provide asynchronous behaviour to the caller.

Interestingly, Node.js uses both approaches. Asynchronous filesystem operations generally use the libuv thread pool, while network socket I/O generally uses operating system event notification mechanisms.

We will explore this distinction in our final phase.

## **6. One common misconception**

Does adding `async` to a function automatically make its computation non-blocking?

```
async function calculate() {
    for (let i = 0; i < 1e9; i++) {
        // Heavy computation
    }
}

calculate();

console.log("Next task");
```

No. The loop still executes on the calling JavaScript thread. The `async` keyword does not automatically create another thread or move computation elsewhere.

This is why understanding threads is more useful than simply knowing asynchronous programming syntax.

## **7. Quick understanding check**

**1****.** **Does asynchronous execution always require another thread?**

Yes
No

**2****.** **An asynchronous task is submitted, but the caller immediately waits for its result using Future.get(). Can the calling thread block?**

Yes
No

**3****.** **Does adding async to a JavaScript function automatically move its computation to another thread?**

Yes
No

## **What you should remember**

|Concept|Key question|
|---|---|
|Concurrency|Can multiple tasks be in progress?|
|Parallelism|Can multiple tasks execute simultaneously?|
|Blocking|Does the calling thread have to wait?|
|Non-blocking|Can the calling thread continue?|
|Synchronous|Is the result returned directly by the operation?|
|Asynchronous|Is the result delivered separately, potentially later?|

These six concepts are closely related but are not interchangeable.

## **Our progress**

Phase 4 — Thread behaviour and execution

CPU-bound vs I/O-bound

Blocking vs non-blocking

Synchronous vs asynchronous

How threads wait for I/O

Thread creation and termination

Thread pools

**Next lesson — How threads actually wait for I/O.**

We will briefly understand how a thread communicates with the operating system, how Linux puts it to sleep, and how it wakes up when data becomes available. Just enough theory to understand the mechanism, without diving into kernel internals.


# **Lesson 10 — How threads wait for I/O**

Phase 4 — Thread behaviour and execution · Lesson 4 of 6

We already know that a thread can sleep while waiting for I/O. But there are three interesting questions we haven't answered yet.

- Who puts the thread to sleep?
    
- Who handles the incoming data while the thread is sleeping?
    
- Who wakes the thread up?
    

The answer involves the operating system.

## **1. User space and kernel space**

There are two execution environments you should know about in Linux.

|User space|Kernel space|
|---|---|
|Where application code normally executes|Where the operating system kernel executes|
|Node.js, Java, Chrome|Linux kernel|
|Restricted access to hardware|Manages hardware and system resources|
|Requests operating system services|Provides operating system services|

Your application cannot directly control the network card or storage hardware. It requests services from the operating system.

This is done through **system calls**.

Some common Linux system calls:

|System call|Purpose|
|---|---|
|`read()`|Read data|
|`write()`|Write data|
|`open()`|Open a file|
|`recv()`|Receive socket data|
|`send()`|Send socket data|
|`close()`|Close a file descriptor|

You don't need to memorize these.

## **2. What happens during blocking I/O?**

Imagine a thread waiting for a response from a database through a network socket.

**Blocking I/O simulation**

1/6
Application — Thread A

## **Running**

Linux kernel

**Receives read request**

CPU executing

**Thread A**

Network

**No data yet**

**Thread executes**

The application requests data using a blocking socket read.

PreviousNext step

Notice that the sleeping thread does not continuously check whether the response has arrived.

Linux manages the waiting and waking mechanism.

Also, waking up does not mean immediately executing. The thread becomes runnable first, and the scheduler decides when it gets CPU time.

## **3. What about non-blocking I/O?**

With non-blocking I/O, if the data is unavailable, the read operation returns immediately.

But imagine you have 1,000 network connections. How do you know which connection has received data?

You could repeatedly check every connection, but that would be inefficient.

Linux provides a mechanism called **epoll**, which allows an application to monitor many file descriptors for I/O readiness.

This means one application thread can monitor many network connections without creating a dedicated waiting thread for each connection.

The application can even sleep inside `epoll_wait()` when there is no useful work available and wake up when a socket becomes ready.

This is an important foundation of the Node.js event loop.

## **4. Practical: Observe actual system calls**

Let's introduce one useful Linux debugging tool: `strace`.

It allows you to observe the system calls made by a process.

Check whether it is installed:

```
strace -V
```

If it isn't installed, you can install it on Ubuntu if you have permission:

```
sudo apt install strace
```

### **Experiment A — Observe a sleeping thread**

```
strace -e trace=clock_nanosleep,nanosleep sleep 3
```

Example output:

```
clock_nanosleep(CLOCK_REALTIME, 0,
{tv_sec=3, tv_nsec=0}, ...) = 0

+++ exited with 0 +++
```

You are observing the application asking Linux to suspend its execution for three seconds.

### **Experiment B — Observe Node.js waiting for events**

```
strace -e trace=epoll_wait,epoll_pwait,epoll_pwait2 \
node -e 'setTimeout(() => console.log("Done"), 3000)'
```

Depending on your Node.js and Linux versions, you may see something similar to:

```
epoll_pwait(13, [], 1024, 2999, NULL, 8) = 0
Done
+++ exited with 0 +++
```

The exact output and system call used may differ.

What matters is that Node.js does not need to continuously consume CPU while waiting for the timer. Its event loop can wait inside the kernel.

That's enough `strace` for now. We don't need to study individual system call arguments.

## **5. Connecting this to Java and Node.js**

Consider 1,000 network connections waiting for incoming data.

**Traditional blocking model**

A thread-per-connection design can require many waiting threads.

**Event-driven model**

One thread can monitor many connections for readiness.

Traditional Java blocking network programming can follow the first model. Node.js network I/O generally follows the second model.

However, Java also supports non-blocking I/O through Java NIO, and modern Java virtual threads provide another approach to managing large numbers of waiting tasks.

These are execution models, not fundamental limitations of either language.

## **What you should remember**

- System calls allow applications to request operating system services.
    
- Linux can put a blocked thread to sleep and wake it when data becomes available.
    
- A sleeping thread does not need to continuously consume CPU.
    
- `epoll` allows applications to monitor many I/O connections efficiently.
    
- `strace` allows you to observe system calls made by applications.
    

You don't need to learn hardware interrupts, device drivers or kernel implementation details for our purposes.

## **Our progress**

Phase 4 — Thread behaviour and execution · 4/6 completed

CPU-bound vs I/O-bound

Blocking vs non-blocking

Synchronous vs asynchronous

How threads wait for I/O

Thread creation and termination

Thread pools

**Next lesson — Thread creation and termination.**

We will understand how threads are created, how they finish, what happens when the main thread terminates, what joining a thread means, and why creating a new thread for every task can be expensive.

# **Lesson 11 — Thread creation and termination**

Phase 4 — Thread behaviour and execution · Lesson 5 of 6

Until now, we have observed existing threads in Linux. Today, we will create our own threads, observe their execution and understand how they terminate.

## **1. How is a thread created?**

When a process starts, it already has an initial thread.

That thread can request the creation of additional threads through a threading library. On Linux, the commonly used native threading interface is called **POSIX threads (pthreads)**.

Java and Node.js provide higher-level abstractions, so you generally don't need to interact with pthreads directly.

When a native thread is created, it receives:

- A unique thread ID.
    
- Its own execution stack.
    
- Its own CPU register state.
    
- Access to the existing process's shared address space.
    
- An entry point — the function it should execute.
    

Unlike creating a separate process, creating a thread does not require a separate process address space.

## **2. Practical: Create threads and observe them in Linux**

We will use Python for this experiment because its threading API is simple and allows us to observe native Linux threads without additional runtime complexity.

Create a file called `threads.py`:

```
import threading
import time
import os

def work():
    print("Worker TID:", threading.get_native_id())
    time.sleep(15)
    print("Worker finished")

print("Process PID:", os.getpid())
print("Main TID:", threading.get_native_id())

t1 = threading.Thread(target=work)
t2 = threading.Thread(target=work)

t1.start()
t2.start()

t1.join()
t2.join()

print("Main finished")
```

Run:

```
python3 threads.py
```

Example output:

```
Process PID: 85000
Main TID: 85000
Worker TID: 85001
Worker TID: 85002
```

While the program is running, open another terminal:

```
ps -T -p 85000
```

Replace `85000` with your actual PID.

Expected output:

```
  PID   SPID TTY      TIME CMD
85000  85000 pts/0    00:00 python3
85000  85001 pts/0    00:00 python3
85000  85002 pts/0    00:00 python3
```

You have now created a multithreaded process yourself.

Notice that `start()` creates and starts the native worker thread, whereas constructing the `Thread` object alone does not start it.

## **3. What is joining a thread?**

You probably noticed these two lines:

```
t1.join()
t2.join()
```

**Joining means waiting for another thread to finish.**

When the main thread calls `t1.join()`, it waits until Thread 1 terminates.

This does not prevent Thread 2 from executing.

**Thread lifecycle simulation**

1/7

Main thread

Starting

Worker 1

Not started

Worker 2

Not started

The main thread begins execution.
PreviousNext step
One possible execution order. Either worker may finish first in practice.

One important point: joining a thread does not start it, stop it or merge it with another thread. It simply waits for its termination.

## **4. Does joining make threads sequential?**

Consider these two examples.

**Example A**

```
t1.start()
t1.join()

t2.start()
t2.join()
```

**Example B**

```
t1.start()
t2.start()

t1.join()
t2.join()
```

Assume each worker takes five seconds.

Assuming independent waiting tasks and negligible overhead.

In Example A, Thread 2 cannot start until Thread 1 finishes.

In Example B, both threads are started before the main thread begins waiting.

This connects directly to the concurrency concepts we learned earlier.

## **5. How does a thread terminate?**

Normally, a thread terminates when the function it was assigned finishes executing.

```
def work():
    print("Working")
    print("Finished")
    # Thread terminates here
```

After termination, its execution resources can be reclaimed. Some resources may remain until the thread is joined or otherwise cleaned up.

Other threads belonging to the same process can continue executing.

However, if the entire process terminates, all its threads terminate as well.

### **What if the main thread finishes first?**

This depends on the runtime and how termination occurs.

|Environment|Behaviour|
|---|---|
|Linux native threads|The initial thread can terminate using `pthread_exit()` while other threads continue|
|Java|The JVM normally remains alive while non-daemon threads are running|
|Python|The interpreter normally waits for non-daemon threads|
|Node.js|The process normally remains alive while referenced workers or active event-loop work keep it alive|

The main thread finishing and the entire process terminating are not necessarily the same thing.

## **6. Is creating a thread expensive?**

Creating a thread is generally cheaper than creating a separate process, but it is not free.

Every native thread requires resources for its stack, execution state, operating system bookkeeping and scheduling.

Imagine an application receiving 10,000 tasks.

**Create threads repeatedly**

# **10,000**

Thread creations for 10,000 tasks

**Reuse existing threads**

# **4**

Example: four reusable worker threads

Why create and destroy a thread for every task when an existing thread could execute the next task?

This is precisely the idea behind **thread pools**, which we will study next.

## **7. Brief connection to Java and Node.js**

**Java:**

```
Thread t = new Thread(() -> {
    System.out.println("Working");
});

t.start();
t.join();
```

**Node.js:**

```
const { Worker } = require("node:worker_threads");

const worker = new Worker("./worker.js");

worker.on("exit", () => {
    console.log("Worker finished");
});
```

Both provide mechanisms for creating additional threads and observing their completion, although their execution and memory models differ.

We will properly explore those differences in Phase 6.

## **What you should remember**

|Operation|Meaning|
|---|---|
|Create|Prepare a thread for execution|
|Start|Begin thread execution|
|Join|Wait for a thread to finish|
|Terminate|End thread execution|
|Reuse|Assign another task to an existing worker thread|

## **Our progress**

Phase 4 — Thread behaviour and execution · 5/6 completed

CPU-bound vs I/O-bound

Blocking vs non-blocking

Synchronous vs asynchronous

How threads wait for I/O

Thread creation and termination

Thread pools

**Next lesson — Thread pools.**

We will understand task queues, reusable worker threads, what happens when all threads are busy, and why applications limit the number of threads they create.

After that, we will enter Phase 5: thread coordination, synchronization, locks and deadlocks.

# **Lesson 12 — Thread pools**

Phase 4 — Thread behaviour and execution · Lesson 6 of 6

In the previous lesson, we learned how to create, start, join and terminate threads.

But what if a process continuously receives new tasks? Should it create a new thread every time?

This is the problem that thread pools solve.

## **1. Why do we need thread pools?**

Imagine a process receives five tasks every second.

Without a thread pool, it might repeatedly do the following:

```
Create thread → Execute task → Terminate thread
Create thread → Execute task → Terminate thread
Create thread → Execute task → Terminate thread
```

Every thread creation and termination introduces overhead. Threads also require memory and operating system resources.

Instead, we can create a limited number of threads and reuse them.

**A thread pool is a collection of reusable worker threads that execute submitted tasks.**

A thread pool typically contains three components:

- **Task queue:** Holds tasks waiting to be executed.
    
- **Worker threads:** Execute tasks.
    
- **Pool management:** Manages worker availability, lifecycle and task submission.
    

## **2. How does a thread pool work?**

Suppose we have three worker threads and eight tasks. Each task takes two seconds.

Instead of creating eight threads, we distribute the tasks among three existing threads.

**Thread pool simulation**

Elapsed: 0 seconds
Task queue — 5 waiting

Task 4

Task 5

Task 6

Task 7

Task 8

**Thread** **1**

TID: 5001

Task 1

Executing

**Thread** **2**

TID: 5002

Task 2

Executing

**Thread** **3**

TID: 5003

Task 3

Executing

Completed tasks: 0 / 8The first three tasks are assigned to workers. The remaining five wait in the queue.
PreviousAdvance 2 seconds
Illustrative execution assuming independent tasks that can overlap.

Notice something important: **the tasks change, but the threads remain the same.**

A task is a piece of work. A thread is the execution unit that performs that work.

They are not the same thing.

## **3. Practical: Create a thread pool**

Let's use Python again to observe native Linux threads without introducing additional runtime complexity.

Create `pool.py`:

```
from concurrent.futures import ThreadPoolExecutor
import threading
import time
import os

def work(task_id):
    tid = threading.get_native_id()

    print(f"Task {task_id} started by thread {tid}")

    time.sleep(5)

    print(f"Task {task_id} finished by thread {tid}")

print("Process PID:", os.getpid())

with ThreadPoolExecutor(max_workers=3) as pool:
    for i in range(1, 9):
        pool.submit(work, i)

print("All tasks completed")
```

Run:

```
python3 pool.py
```

Example output:

```
Process PID: 85000

Task 1 started by thread 85001
Task 2 started by thread 85002
Task 3 started by thread 85003

Task 1 finished by thread 85001
Task 4 started by thread 85001

Task 2 finished by thread 85002
Task 5 started by thread 85002

Task 3 finished by thread 85003
Task 6 started by thread 85003
...
```

Notice that Task 1 and Task 4 are executed by the same thread.

While the program is running, open another terminal and execute:

```
ps -T -p 85000
```

Replace `85000` with your actual PID.

You should see approximately four threads:

|PID|TID|Responsibility|
|---|---|---|
|85000|85000|Main thread|
|85000|85001|Pool worker 1|
|85000|85002|Pool worker 2|
|85000|85003|Pool worker 3|

Eight tasks, three worker threads, one main thread and one process.

The entire program should take approximately 15 seconds because the waiting tasks execute in three batches.

## **4. What happens when a worker has no task?**

Does it continuously check the queue?

Normally, no. That would unnecessarily consume CPU.

An idle worker typically waits using a synchronization mechanism until a new task becomes available.

The worker's lifecycle continues until the pool is shut down or the worker is retired.

This connects directly to what we learned about sleeping threads and waking them up.

## **5. What happens when all threads are busy?**

This is called **thread pool saturation**.

Suppose your pool has four workers and receives 100 tasks.

Four tasks can be assigned immediately. The remaining 96 must wait, assuming the queue can accommodate them.

**Thread pool capacity simulator**

Worker threads

**4**

Submitted tasks

**20**

Duration per task

**2** **seconds**

Assigned

# **4**

Queued

# **16**

Idle workers

# **0**

T1
T2
T3
T4
Estimated time to complete all tasks

# **10** **seconds**

Assumes independent waiting tasks, equal task durations, sufficient resources and negligible overhead.

If tasks arrive faster than workers can complete them, the queue keeps growing.

Depending on the pool configuration, new tasks may eventually be rejected, delayed or handled by the submitting thread.

This is why unlimited task queues can also become a problem.

## **6. How many threads should a pool have?**

Remember your machine has six physical cores and twelve logical CPUs.

Does that mean every thread pool should have twelve threads?

No. It depends on the workload.

|Workload|General approach|
|---|---|
|CPU-bound|Start around the available CPU capacity and measure performance|
|I/O-bound|More workers than CPU cores may be beneficial|
|Mixed workload|Measure and adjust according to resource usage|

For CPU-bound tasks, too many threads compete for the same CPU resources.

For blocking I/O-bound tasks, additional threads can be useful because many workers spend time sleeping.

There is no universally correct thread pool size.

## **7. Brief mapping to Java and Node.js**

### **Java**

```
ExecutorService pool =
    Executors.newFixedThreadPool(3);

for (int i = 0; i < 8; i++) {
    pool.submit(() -> {
        System.out.println(
            Thread.currentThread().getName()
        );
    });
}

pool.shutdown();
```

This creates a pool with up to three reusable worker threads.

### **Node.js**

Node.js has an internal thread pool provided by libuv. Its default size is four.

It is used for operations such as certain filesystem, cryptography, compression and DNS operations.

You can configure its size before starting Node.js:

```
UV_THREADPOOL_SIZE=8 node app.js
```

However, the libuv thread pool does not execute arbitrary JavaScript functions. For that, Node.js provides `worker_threads`, which can also be organized into a reusable worker pool.

We will explore both properly in Phase 6.

## **What you should remember**

|Concept|Meaning|
|---|---|
|Thread pool|Collection of reusable threads|
|Task|Piece of work assigned to a thread|
|Task queue|Tasks waiting for available workers|
|Idle worker|Thread waiting for work|
|Saturation|All workers are occupied|
|Shutdown|Stop accepting work and manage worker termination|

The most important takeaway is that **the number of tasks does not have to equal the number of threads.**

## **Overall learning progress**

Phase 1 — Process fundamentals

Completed

Phase 2 — Thread fundamentals

Completed

Phase 3 — CPU and execution concepts

Completed

Phase 4 — Thread behaviour and execution

Completed

Phase 5 — Thread coordination and communication

Next phase

Phase 6 — Java and Node.js mapping

Upcoming
4 of 6 phases completed

**Next lesson — Race conditions and critical sections.**

We are entering Phase 5. Until now, we have mainly learned how threads execute. From here, we will learn how multiple threads safely work together when they share resources.

This will introduce thread safety, mutexes, locks, atomic operations, semaphores and deadlocks. We will keep each concept small and practical.
# **Lesson 13 — Race conditions and critical sections**

Phase 5 — Thread coordination and communication

Until now, we have learned how threads execute independently. But remember that threads belonging to the same process share memory.

What happens when two threads try to modify the same data?

## **1. Understanding the problem**

Imagine a process containing two threads and a shared variable:

```
int count = 0;
```

Both threads execute:

```
count++;
```

What should the final value be?

Obviously, we expect `2`. However, the actual result could be `1`.

Why? Because `count++` is conceptually composed of three operations:

```
1. Read the current value
2. Increment the value
3. Write the updated value
```

A single line of code does not necessarily mean a single indivisible operation.

## **2. How does a race condition happen?**

Walk through this simulation.

**Race condition simulation**

Step 1/7
Shared memory

# **count =** **0**

**Thread** **A**

count++

Ready

**Thread** **B**

count++

Ready

Both threads are about to increment the shared variable.
PreviousNext step

This is a **race condition**: the correctness of the result depends on the timing or execution order of concurrent operations.

Sometimes the result will be correct. Sometimes it won't.

That unpredictability makes race conditions particularly difficult to debug.

## **3. Does a race condition require multiple CPU cores?**

No. This connects directly to our Linux scheduling lesson.

Even on a machine with only one logical CPU, the following can happen:

The threads never execute simultaneously, but the result is still incorrect.

**Concurrency alone is sufficient for a race condition. Parallelism is not required.**

## **4. Practical experiment using Java**

Let's use Java because it allows us to demonstrate shared-memory concurrency directly.

Create `RaceCondition.java`:

```
public class RaceCondition {

    static int count = 0;

    public static void main(String[] args)
            throws InterruptedException {

        Runnable task = () -> {
            for (int i = 0; i < 1_000_000; i++) {
                count++;
            }
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);

        t1.start();
        t2.start();

        t1.join();
        t2.join();

        System.out.println("Expected: 2000000");
        System.out.println("Actual: " + count);
    }
}
```

Compile and execute:

```
javac RaceCondition.java
java RaceCondition
```

Possible output:

```
Expected: 2000000
Actual: 1245783
```

Run it multiple times:

```
for i in {1..5}; do java RaceCondition; done
```

You may observe a different result every time.

The incorrect result is not guaranteed on every execution. Occasionally, you might even receive the expected value.

Notice that we used `join()` correctly. Both threads have finished before we print the result.

**Joining threads does not prevent race conditions.** It only waits for their completion.

## **5. What is a critical section?**

A critical section is a section of code that accesses shared resources and requires coordination to maintain correctness.

In our example:

```
count++;
```

This is the critical section that needs protection.

Consider a slightly larger example:

```
if (balance >= amount) {
    balance = balance - amount;
}
```

Both checking and updating the balance need to be coordinated. Protecting only the subtraction would not necessarily be sufficient.

One common solution is to allow only one thread at a time to execute the protected critical section.

This is called **mutual exclusion**.

We will learn how to implement it in the next lesson.

## **6. Can separate processes have race conditions?**

Yes, although separate processes normally do not share ordinary variables, they can access the same external resources.

|Shared resource|Possible race condition|
|---|---|
|Process memory|Two threads increment the same variable|
|File|Two processes overwrite the same file|
|Database|Two requests update the same record|
|Shared cache|Two application instances modify the same value|
|Shared memory region|Multiple processes modify the same data|

The underlying problem is concurrent access to shared resources without sufficient coordination.

## **7. Brief connection to Java and Node.js**

Java can experience race conditions when multiple threads access shared mutable objects.

But what about Node.js, where ordinary JavaScript executes on a single thread?

Consider:

```
let count = 0;

async function increment() {
    const current = count;

    await new Promise(resolve => setTimeout(resolve, 100));

    count = current + 1;
}

async function main() {
    await Promise.all([
        increment(),
        increment()
    ]);

    console.log(count);
}

main();
```

Output:

```
1
```

Both asynchronous operations read `0` before either updates the variable.

There is only one JavaScript execution thread, but we still have a race condition because the operations interleave across an asynchronous boundary.

This is why being single-threaded does not automatically make an application safe from race conditions.

## **What you should remember**

|Concept|Meaning|
|---|---|
|Shared mutable state|Data that multiple execution paths can access and modify|
|Race condition|Correctness depends on execution timing or ordering|
|Lost update|One operation overwrites another operation's update|
|Critical section|Code accessing shared resources that requires coordination|
|Mutual exclusion|Allowing only one participant at a time into a protected section|

The problem is not simply having multiple threads. The problem is **uncoordinated concurrent access to shared mutable resources.**

## **Our progress**

Phase 5 — Thread coordination and communication

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Thread safety, mutex and locks.**

We will fix the Java program we wrote today, understand how threads acquire and release locks, and see what happens to a thread when another thread already holds the lock.


# **Lesson 14 — Thread safety, mutex and locks**

Phase 5 — Thread coordination and communication

In our previous lesson, we discovered that two threads executing `count++` could produce an incorrect result.

Today, we will understand how threads coordinate with each other to prevent that problem.

## **1. What is thread safety?**

A piece of code is thread-safe if it behaves correctly when accessed concurrently by multiple threads.

Consider our previous example:

```
static int count = 0;

static void increment() {
    count++;
}
```

This method is not thread-safe because multiple threads can read and update `count` without coordination.

To make it thread-safe, we need to ensure that the shared variable is updated correctly regardless of how Linux schedules the threads.

One way to achieve this is through a **mutex**.

## **2. What is a mutex?**

Mutex stands for **mutual exclusion**.

A mutex is a synchronization mechanism that allows only one thread at a time to hold a particular lock.

Imagine a room with one key. Anyone who wants to enter must first acquire the key. If someone already has it, everyone else must wait.

Threads follow a similar pattern:

```
Acquire lock
    Execute critical section
Release lock
```

Let's see how this fixes our previous race condition.

**Mutex simulation**

Step 1/8

**Thread** **A**

Ready

**Thread** **B**

Ready

**Critical section**

Lock owner: None

# **count =** **0**

Both threads want to increment the shared variable.
PreviousNext step

The result is now correctly `2`.

Notice that we did not prevent both threads from running concurrently. We only prevented them from entering the same protected critical section simultaneously.

## **3. What happens to a thread waiting for a lock?**

This connects directly to our Linux scheduling lessons.

Suppose Thread A holds a mutex and Thread B attempts to acquire it.

Depending on the mutex implementation, Thread B may briefly retry acquiring the lock and then be put to sleep by the operating system.

When Thread A releases the lock, a waiting thread can be awakened and attempt to acquire it.

On Linux, synchronization implementations commonly use a mechanism called **futex** (fast userspace mutex) to efficiently manage contended locks.

You only need to recognize the name. We don't need to study its internals.

## **4. Practical: Fix our Java race condition**

Take the Java program from our previous lesson and modify it.

Create `ThreadSafety.java`:

```
public class ThreadSafety {

    static int count = 0;

    static synchronized void increment() {
        count++;
    }

    public static void main(String[] args)
            throws InterruptedException {

        Runnable task = () -> {
            for (int i = 0; i < 1_000_000; i++) {
                increment();
            }
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);

        t1.start();
        t2.start();

        t1.join();
        t2.join();

        System.out.println("Expected: 2000000");
        System.out.println("Actual: " + count);
    }
}
```

Compile and run:

```
javac ThreadSafety.java
java ThreadSafety
```

Expected output:

```
Expected: 2000000
Actual: 2000000
```

Run it multiple times:

```
for i in {1..5}; do java ThreadSafety; done
```

You should consistently receive the correct result.

The only significant change from our previous example is the `synchronized` keyword.

Java uses the class's intrinsic lock (monitor) for this static synchronized method. Only one thread at a time can execute code protected by that same lock.

## **5. Explicit locks**

Java also allows us to acquire and release locks explicitly.

```
import java.util.concurrent.locks.ReentrantLock;
```

```
static final ReentrantLock lock = new ReentrantLock();

static void increment() {
    lock.lock();

    try {
        count++;
    } finally {
        lock.unlock();
    }
}
```

Here, you can clearly see the three operations we discussed earlier.

**lock.lock()**

Acquire the lock

**count++**

Execute protected critical section

**lock.unlock()**

Release the lock

Why use `finally`?

Because if an exception occurs inside the critical section, the lock still needs to be released. Otherwise, other threads could remain waiting indefinitely.

|`synchronized`|`ReentrantLock`|
|---|---|
|Automatic lock acquisition|Explicit lock acquisition|
|Automatic lock release|Explicit lock release|
|Simpler to use|More control|
|Built into Java|Provided by Java's concurrency library|

Both provide mutual exclusion and memory visibility guarantees when used correctly.

## **6. Do locks reduce performance?**

Yes, they can.

Imagine three threads, each performing five seconds of work.

If all five seconds are protected by the same lock, the work becomes sequential.

**Lock contention simulator**

Three threads, five seconds of work each.
Time spent inside the lock

**1****s**

■ Locked work■ Independent work■ Waiting
Estimated total completion time

# **7** **seconds**

Illustrative model assuming sufficient execution resources and no other bottlenecks.

Try increasing the time spent inside the lock.

The more work we protect unnecessarily, the more we reduce concurrency.

This is why we generally want to **keep critical sections as small as correctness allows.**

## **7. Important things to understand about locks**

|Question|Answer|
|---|---|
|Does a lock stop every thread in a process?|No|
|Can other threads execute unrelated code?|Yes|
|Can a waiting thread go to sleep?|Yes|
|Does a lock automatically protect a variable everywhere?|No, all conflicting accesses must follow the same synchronization rules|
|Can different locks be held simultaneously?|Yes|
|Does a normal in-process lock protect separate application processes?|No|

That last point is particularly important. A Java `synchronized` method does not automatically protect shared database records from another JVM or Node.js process.

## **8. Brief connection to Node.js**

Ordinary synchronous JavaScript running on a single thread does not require a mutex to protect a simple increment:

```
count++;
```

However, operations that interleave across `await` boundaries can still have race conditions.

Node.js worker threads that access shared memory also require appropriate synchronization.

We will explore those differences in our final mapping phase.

## **What you should remember**

- **Thread safety:** Correct behaviour under concurrent access.
    
- **Mutex:** A mechanism for mutual exclusion.
    
- **Lock:** Controls access to a protected resource.
    
- **Lock contention:** Multiple threads competing for the same lock.
    
- **Critical section:** Code that requires coordinated access.
    

The purpose of a lock is not to stop multithreading. It is to make concurrent execution safe where coordination is necessary.

## **Our progress**

Phase 5 — Thread coordination and communication

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Atomic operations.**

We will understand how certain operations can be performed indivisibly without explicitly acquiring a mutex, what `AtomicInteger` does in Java, and the basic idea behind Compare-And-Swap (CAS).

# **Lesson 15 — Atomic operations**

Phase 5 — Thread coordination and communication

In our previous lesson, we solved a race condition using locks. But do we really need to acquire and release a lock just to increment a number?

Not necessarily. This is where atomic operations come in.

## **1. What is an atomic operation?**

An atomic operation is an operation that appears indivisible to other concurrent threads. Other threads cannot observe or interfere with an intermediate state of that operation.

Remember our example:

```
count++;
```

Although it is a single line of code, it involves three conceptual steps:

```
Read → Increment → Write
```

Another thread can interfere between these steps.

An atomic increment, however, performs the update as one indivisible operation from the perspective of other threads.

**Non-atomic increment**

Other threads may interfere between steps.

**Atomic increment**

One indivisible update from other threads' perspective.

Atomic does not necessarily mean a single CPU instruction or that the thread cannot be interrupted. It means the operation has indivisible observable behaviour.

## **2. Atomic operations vs mutex**

Previously, we wrote:

```
static synchronized void increment() {
    count++;
}
```

Now we can write:

```
static AtomicInteger count = new AtomicInteger(0);

static void increment() {
    count.incrementAndGet();
}
```

Both solve our counter race condition, but they use different mechanisms.

|Mutex|Atomic operation|
|---|---|
|Protects a critical section|Performs an indivisible operation|
|Threads may block waiting for a lock|Common atomic operations avoid mutex blocking|
|Can protect multiple related operations|Usually protects a specific update|
|Requires lock coordination|Often uses CPU-supported atomic instructions|

## **3. How does an atomic update work?**

One important mechanism is **Compare-And-Swap (CAS)**.

CAS conceptually accepts three things:

```
Current memory location
Expected value
New value
```

It updates the value only if the current value matches the expected value.

For example:

```
Current count: 10

Expected value: 10
New value:      11

Result: Success
```

But if another thread has already changed the value:

```
Current count: 11

Expected value: 10
New value:      11

Result: Failure
```

The comparison and conditional update happen atomically.

## **4. How CAS prevents a race condition**

**Compare-And-Swap simulation**

Step 1/6
Shared memory

# **count =** **0**

**Thread** **A**

Ready

**Thread** **B**

Ready

Both threads want to increment count.
PreviousNext step

Notice that neither thread explicitly acquired a mutex.

Thread B simply detected that its expected value was outdated and retried.

This is a conceptual CAS-based increment. Actual atomic increment implementations may use other CPU-supported atomic instructions instead of a CAS retry loop.

## **5. Practical experiment in Java**

Let's fix our original race condition again, this time without `synchronized`.

Create `AtomicExample.java`:

```
import java.util.concurrent.atomic.AtomicInteger;

public class AtomicExample {

    static AtomicInteger count = new AtomicInteger(0);

    public static void main(String[] args)
            throws InterruptedException {

        Runnable task = () -> {
            for (int i = 0; i < 1_000_000; i++) {
                count.incrementAndGet();
            }
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);

        t1.start();
        t2.start();

        t1.join();
        t2.join();

        System.out.println(count.get());
    }
}
```

Run:

```
javac AtomicExample.java
java AtomicExample
```

Expected output:

```
2000000
```

You now know three different ways to implement the same counter.

|Implementation|Thread-safe?|
|---|---|
|`count++`|No|
|`synchronized` with `count++`|Yes|
|`ReentrantLock` with `count++`|Yes|
|`AtomicInteger.incrementAndGet()`|Yes|

## **6. Can atomic operations replace all locks?**

No. This is particularly important.

Consider:

```
AtomicInteger balance = new AtomicInteger(1000);
```

And a withdrawal operation:

```
if (balance.get() >= 800) {
    balance.addAndGet(-800);
}
```

Both `get()` and `addAndGet()` are individually atomic.

But the entire operation is not atomic.

Two threads attempting to withdraw 800 each

|   |   |   |
|---|---|---|
|**Thread A**|**Thread B**|**Balance**|
|Check: sufficient|—|1000|
|—|Check: sufficient|1000|
|Withdraw 800|—|200|
|—|Withdraw 800|-600|

We still have a race condition because checking and updating are separate operations.

We could solve this using a lock or a correctly implemented CAS loop that checks the balance again whenever the update fails.

**Multiple atomic operations do not automatically make the entire sequence atomic.**

## **7. What about Linux and the CPU?**

Modern CPUs provide special atomic instructions that allow threads to safely coordinate updates to shared memory.

Java, native threading libraries and other runtimes use these capabilities to implement atomic variables and synchronization mechanisms.

You don't need to understand assembly instructions, CPU cache coherence or binary representation for our current purposes.

Just understand that atomic operations are supported at a lower level than ordinary application code.

Also, atomic operations are not always faster than locks. Heavy contention and repeated CAS failures can introduce their own performance costs.

## **8. Brief connection to Node.js**

Node.js also supports atomic operations when worker threads share memory through `SharedArrayBuffer`.

```
const buffer = new SharedArrayBuffer(4);
const count = new Int32Array(buffer);

Atomics.add(count, 0, 1);

console.log(Atomics.load(count, 0));
```

Output:

```
1
```

Java's `AtomicInteger` and JavaScript's `Atomics` provide similar fundamental guarantees for individual atomic updates to shared memory.

We will revisit this during our final mapping phase.

## **9. Quick understanding check**

**1****.** **Is an ordinary count++ operation necessarily atomic?**

Yes
No

**2****.** **What happens when CAS finds that the expected value differs from the current value?**

It overwrites the value anyway
The conditional update fails
The process terminates

**3****.** **Do two individually atomic operations automatically form one atomic operation?**

Yes
No

## **What you should remember**

- Atomicity means an indivisible observable operation.
    
- CAS updates a value only if it matches the expected value.
    
- Atomic variables can prevent simple shared-memory race conditions without explicit mutexes.
    
- Locks are useful for protecting more complex critical sections.
    
- Multiple atomic operations do not automatically make a sequence atomic.
    

## **Our progress**

Phase 5 — Thread coordination and communication · 4/8 topics completed

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Semaphores.**

A mutex allows one thread at a time to access a protected resource. But what if we want to allow exactly three or five threads at a time?

That is the problem semaphores solve. They will also help you understand resource pools, concurrency limits and database connection management later.

# **Lesson 16 — Semaphores**

Phase 5 — Thread coordination and communication · Topic 5 of 8

Previously, we learned that a mutex allows only one thread at a time to enter a protected critical section.

But what if a resource can safely accommodate three threads at a time instead of just one?

This is where semaphores become useful.

## **1. What is a semaphore?**

A semaphore is a synchronization mechanism that controls how many threads can access a resource or perform an operation concurrently.

It maintains a counter representing available **permits**.

Imagine a parking area with three parking spaces and five cars.

The first three cars can enter. The remaining two must wait until a parking space becomes available.

A semaphore works similarly.

```
Acquire permit
    Perform work
Release permit
```

- `acquire()` — obtains a permit. If none is available, the calling thread waits.
    
- `release()` — returns a permit, allowing another waiting thread to proceed.
    

## **2. How does a semaphore work?**

**Semaphore simulation**

Step 1/7
Total permits

# **3**

Available permits

# **3**

Resource — maximum three concurrent users

Available

Available

Available

Pending threads

Thread 1

Thread 2

Thread 3

Thread 4

Thread 5

Completed: 0/5 threadsInitially, all three permits are available.
PreviousNext step
One possible acquisition order. Semaphores do not necessarily guarantee FIFO ordering.

Notice that five threads exist, but only three are permitted to access the protected resource at any given time.

## **3. Mutex vs semaphore**

There are two common types of semaphores: binary semaphores and counting semaphores.

|Property|Mutex|Binary semaphore|Counting semaphore|
|---|---|---|---|
|Available capacity|1|0 or 1|Multiple permits|
|Concurrent access|One thread|One permit holder|Multiple permit holders|
|Ownership|Yes|Generally no|Generally no|
|Primary purpose|Mutual exclusion|Signalling or access control|Resource and concurrency control|

A binary semaphore can provide mutual exclusion, but it is not exactly the same as a mutex.

A mutex generally must be released by the thread that acquired it. A semaphore does not inherently have that ownership restriction.

## **4. Practical experiment in Java**

Create `SemaphoreExample.java`:

```
import java.util.concurrent.Semaphore;

public class SemaphoreExample {

    static final Semaphore semaphore = new Semaphore(3);

    static void work() {
        String name = Thread.currentThread().getName();

        try {
            System.out.println(name + " waiting");

            semaphore.acquire();

            try {
                System.out.println(name + " acquired permit");

                Thread.sleep(3000);

                System.out.println(name + " finished");
            } finally {
                semaphore.release();
            }

        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    public static void main(String[] args) {
        for (int i = 1; i <= 5; i++) {
            new Thread(
                SemaphoreExample::work,
                "Worker-" + i
            ).start();
        }
    }
}
```

Compile and run:

```
javac SemaphoreExample.java
java SemaphoreExample
```

Possible output:

```
Worker-1 acquired permit
Worker-2 acquired permit
Worker-3 acquired permit

Worker-4 waiting
Worker-5 waiting

Worker-1 finished
Worker-4 acquired permit

Worker-2 finished
Worker-5 acquired permit
...
```

The exact execution order may differ, but no more than three workers will hold permits simultaneously.

Try changing:

```
new Semaphore(3);
```

To:

```
new Semaphore(1);
```

Now only one worker can perform the protected work at a time.

Then try five permits and observe the difference.

## **5. What happens to waiting threads in Linux?**

Remember our previous lessons about blocking and scheduling?

When a thread cannot acquire a permit, it can be suspended until a permit becomes available.

A waiting thread generally doesn't need to continuously consume CPU.

This is another practical application of the thread sleeping and waking mechanisms we learned earlier.

## **6. Thread pool vs semaphore**

This is an important distinction because both can limit concurrency.

Imagine ten tasks and a concurrency limit of three.

**Thread pool**

Three reusable threads execute ten tasks.

**Semaphore**

Ten threads exist, but only three can access the resource.

|Thread pool|Semaphore|
|---|---|
|Manages worker threads|Manages permits|
|Executes submitted tasks|Controls access to resources|
|Reuses threads|Does not create threads|
|Limits worker availability|Limits concurrent access|

You can also use both together.

For example, a thread pool may contain 20 workers, while a semaphore allows only five workers to access a particular external service concurrently.

## **7. Brief connection to real backend development**

Suppose your application has:

- 100 request-handling threads.
    
- 10 database connections.
    
- 100 incoming requests requiring a database connection.
    

Only ten requests can use those connections at once.

The others must wait for a connection to become available or eventually time out.

This is conceptually similar to a semaphore with ten permits, although an actual database connection pool also manages the connections themselves.

In Java, we have `java.util.concurrent.Semaphore`.

In Node.js, asynchronous semaphore implementations can limit concurrent operations without blocking the main JavaScript thread while waiting for a permit.

The underlying concept remains the same.

## **8. Quick understanding check**

**1****.** **A semaphore has 5 permits and 20 threads attempt to acquire them. How many can initially acquire a permit?**

20
5
1

**2****.** **Does creating a semaphore automatically create worker threads?**

Yes
No

**3****.** **Can a process have 100 threads but use a semaphore to restrict access to a resource to 3 threads?**

Yes
No

## **What you should remember**

|Concept|Purpose|
|---|---|
|Mutex|Allow one thread to access a protected section|
|Semaphore|Allow a limited number of concurrent accesses|
|Atomic operation|Perform an indivisible update|
|Thread pool|Manage and reuse worker threads|

## **Our progress**

Phase 5 — Thread coordination and communication · 5/8 topics completed

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Deadlocks.**

What happens when Thread A holds a lock that Thread B needs, while Thread B holds a lock that Thread A needs?

Neither can proceed. We will understand why this happens, how to reproduce it and how to prevent it.

# **Lesson 17 — Deadlocks**

Phase 5 — Thread coordination and communication · Topic 6 of 8

We have learned how locks help threads safely access shared resources. However, incorrect use of locks can introduce another problem: deadlocks.

## **1. What is a deadlock?**

A deadlock occurs when two or more threads wait indefinitely for resources held by one another, preventing them from making further progress.

Imagine two threads and two locks.

- Thread A acquires Lock 1.
    
- Thread B acquires Lock 2.
    
- Thread A needs Lock 2 to continue.
    
- Thread B needs Lock 1 to continue.
    

Neither thread can proceed because neither releases its existing lock.

Each thread holds the resource that the other thread needs.

This is called a **circular wait**.

## **2. How does a deadlock happen?**

**Deadlock simulation**

Step 1/5

**Thread** **A**

Ready

**Thread** **B**

Ready

**Lock** **1**

Owner: Available

**Lock** **2**

Owner: Available

Both threads are ready to execute.

PreviousNext step

## **3. Practical: Create a deadlock in Java**

Create `DeadlockExample.java`:

```
public class DeadlockExample {

    static final Object lock1 = new Object();
    static final Object lock2 = new Object();

    static void pause() {
        try {
            Thread.sleep(1000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    public static void main(String[] args) {

        Thread t1 = new Thread(() -> {
            synchronized (lock1) {
                System.out.println("A acquired Lock 1");

                pause();

                synchronized (lock2) {
                    System.out.println("A acquired Lock 2");
                }
            }
        }, "Thread-A");

        Thread t2 = new Thread(() -> {
            synchronized (lock2) {
                System.out.println("B acquired Lock 2");

                pause();

                synchronized (lock1) {
                    System.out.println("B acquired Lock 1");
                }
            }
        }, "Thread-B");

        t1.start();
        t2.start();
    }
}
```

Compile and run:

```
javac DeadlockExample.java
java DeadlockExample
```

Likely output:

```
A acquired Lock 1
B acquired Lock 2
```

The program will typically remain stuck here. The pauses make the deadlock likely, although the precise scheduling order is not guaranteed.

**Important:** `Thread.sleep()` does not release a lock that the thread already holds.

Both threads sleep briefly while holding their respective locks, wake up and then attempt to acquire each other's locks.

## **4. Can we detect this in Linux?**

Yes. This is where our earlier Linux knowledge becomes useful.

While the Java program is stuck, open another terminal.

Find the process:

```
jps -l
```

Example:

```
85000 DeadlockExample
85020 jdk.jcmd/sun.tools.jps.Jps
```

Inspect its Linux threads:

```
ps -T -p 85000 -o pid,tid,stat,pcpu,comm
```

Replace `85000` with your actual PID.

You may find that the deadlocked threads are sleeping and consuming practically no CPU.

However, Linux thread states alone cannot tell us whether those threads are deadlocked or simply waiting normally.

Java provides a more useful diagnostic tool:

```
jstack 85000
```

Look near the bottom of the output. You should find something similar to:

```
Found one Java-level deadlock:

"Thread-A":
  waiting to lock a monitor
  which is held by "Thread-B"

"Thread-B":
  waiting to lock a monitor
  which is held by "Thread-A"

Found 1 deadlock.
```

This is a real debugging technique used by Java developers.

After inspecting the output, press `Ctrl+C` in the original terminal to terminate the demonstration.

## **5. Why do deadlocks occur?**

There are four classical necessary conditions for a resource deadlock, known as the Coffman conditions.

|Condition|Meaning|
|---|---|
|Mutual exclusion|A resource can only be held by one thread at a time|
|Hold and wait|A thread holds one resource while waiting for another|
|No preemption|A held resource cannot simply be taken away|
|Circular wait|Threads form a cycle of dependencies|

Preventing any one of these conditions prevents this type of deadlock.

You don't need to memorize the formal terminology. Understanding circular wait is the most useful starting point.

## **6. How do we prevent deadlocks?**

One of the simplest approaches is **consistent lock ordering**.

Our problematic code acquires locks in different orders:

**Thread A**

Lock 1
Lock 2

**Thread B**

Lock 2
Lock 1

Inconsistent ordering — deadlock possible

Instead, make both threads acquire Lock 1 before Lock 2.

**Thread** **A**

Lock 1
Lock 2

**Thread** **B**

Lock 1
Lock 2

Consistent ordering — prevents this circular wait

Modify Thread B in our previous Java example:

```
Thread t2 = new Thread(() -> {
    synchronized (lock1) {
        System.out.println("B acquired Lock 1");

        pause();

        synchronized (lock2) {
            System.out.println("B acquired Lock 2");
        }
    }
}, "Thread-B");
```

Run the program again.

Both threads should now finish successfully.

Other prevention techniques include avoiding unnecessary nested locks, keeping critical sections small and using timed lock acquisition through methods such as `ReentrantLock.tryLock()`.

## **7. Deadlock vs other thread problems**

There are three related concepts worth knowing.

|Problem|Behaviour|
|---|---|
|Deadlock|Threads wait for each other indefinitely|
|Starvation|A thread repeatedly fails to obtain the resources it needs|
|Livelock|Threads remain active but repeatedly react to each other without making useful progress|

A deadlocked application does not necessarily consume high CPU. A livelocked application, on the other hand, may consume significant CPU while accomplishing nothing useful.

## **8. Connection to real backend development**

Deadlocks are not limited to threads sharing memory. They can also occur between database transactions.

For example:

|Transaction A|Transaction B|
|---|---|
|Locks database record 1|Locks database record 2|
|Attempts to update record 2|Attempts to update record 1|
|Waits for B|Waits for A|

Many database engines detect such deadlocks and abort one of the transactions so the other can proceed.

The fundamental concept is exactly the same as our Java example.

Node.js applications can also encounter deadlocks involving asynchronous locks, database transactions or worker threads. Having a single JavaScript execution thread does not eliminate the possibility of circular dependencies.

## **9. Quick understanding check**

**1****.** **Does a deadlocked thread necessarily consume high CPU?**

Yes
No

**2****.** **Does Thread.sleep() release a Java synchronized lock?**

Yes
No

**3****.** **Which technique helps prevent circular waits?**

Creating more threads
Acquiring locks in a consistent order
Increasing CPU capacity

## **What you should remember**

- Deadlocks occur when threads become stuck waiting for resources held by one another.
    
- Deadlocked threads can consume almost no CPU.
    
- Consistent lock ordering helps prevent circular waits.
    
- Java's `jstack` can help detect Java-level deadlocks.
    
- Deadlocks can occur between threads, processes and database transactions.
    

## **Our progress**

Phase 5 — Thread coordination and communication · 6/8 topics completed

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Inter-process communication (IPC).**

Remember that separate processes normally have isolated memory. So how do they communicate?

We will understand pipes, sockets, shared memory and message passing through small Linux experiments. After that, we will compare processes and threads before entering our final Java and Node.js mapping phase.

# **Lesson 18 — Inter-process communication (IPC)**

Phase 5 — Thread coordination and communication · Topic 7 of 8

Remember one of the fundamental differences between processes and threads:

Threads belonging to the same process share an address space, whereas separate processes normally have isolated memory.

So how does one process send information to another process?

This is where **Inter-process communication (IPC)** comes in.

## **1. Why do we need IPC?**

Imagine two separate processes.

Process A cannot simply access Process B's variables.

If they need to exchange information, they must use a communication mechanism.

Linux provides several such mechanisms.

|IPC mechanism|Purpose|
|---|---|
|Pipes|Transfer data between processes|
|Named pipes|Communicate through a named channel|
|Sockets|Bidirectional communication locally or over a network|
|Shared memory|Allow processes to access a common memory region|
|Message queues|Exchange structured messages|
|Signals|Notify a process about an event|

We will focus on the most useful ones.

## **2. Pipes**

You have probably already used IPC without realizing it.

Run this command:

```
ls | wc -l
```

What actually happens here?

Linux connects the output of the `ls` process to the input of the `wc` process through a pipe.

These are two separate processes communicating through the operating system.

They do not need to share ordinary variables or directly access each other's memory.

### **What happens if the pipe is empty?**

If the reading thread uses blocking I/O and the pipe is empty, it can sleep until data becomes available, provided a writer still has the pipe open.

If the pipe becomes full, a blocking writer may also have to wait.

This connects directly to our previous lessons about blocking, sleeping threads and Linux scheduling.

## **3. Practical: Communicate between two terminals**

Ordinary anonymous pipes are commonly used between processes connected by a shell or related through process creation.

A **named pipe**, also called a FIFO, allows independently started processes to communicate using a filesystem path.

### **Terminal 1**

Create a named pipe:

```
mkfifo demo_pipe
```

Now read from it:

```
cat demo_pipe
```

You will notice that the terminal waits.

### **Terminal 2**

Navigate to the same directory and execute:

```
echo "Hello from another process" > demo_pipe
```

Terminal 1 will display:

```
Hello from another process
```

You just communicated between independently started processes.

When finished, remove the named pipe:

```
rm demo_pipe
```

## **4. Sockets**

Sockets are probably the most relevant IPC mechanism for you as a backend developer.

Imagine your Node.js application communicating with a MongoDB database running on the same machine.

Both applications are separate processes with independent memory. They communicate by sending and receiving data through sockets.

There are two relevant socket types:

|Socket type|Usage|
|---|---|
|Unix domain socket|Communication between processes on the same machine|
|TCP socket|Communication on the same machine or across a network|

### **Practical: Observe sockets in Linux**

Run:

```
ss -tlnp
```

This displays listening TCP sockets.

To inspect Unix domain sockets:

```
ss -xl
```

You may discover sockets belonging to services already running on your machine.

You don't need to understand networking protocols deeply for this lesson.

The important point is that **a socket allows separate processes to exchange data without sharing their ordinary memory.**

## **5. Shared memory**

Remember that we said processes have isolated memory?

Linux also allows processes to explicitly share a particular memory region.

Both processes can access the same underlying memory region.

Shared memory can be very efficient because processes can exchange data without repeatedly copying it through a communication channel.

However, what problem does this introduce?

**Race conditions.**

If both processes modify the shared memory simultaneously, we may need process-shared mutexes, semaphores or atomic operations.

Everything we learned in the previous lessons becomes relevant again.

## **6. Signals**

Signals are another form of inter-process communication, primarily used for notifications rather than transferring large amounts of data.

You have already used signals in our previous practical exercises.

```
kill $PID
```

By default, this sends a `SIGTERM` signal to the specified process.

|Signal|Purpose|
|---|---|
|SIGTERM|Request process termination|
|SIGKILL|Force process termination|
|SIGINT|Interrupt execution, commonly through Ctrl+C|
|SIGSTOP|Suspend execution|
|SIGCONT|Resume suspended execution|

### **Practical experiment**

```
sleep 300 &
PID=$!
```

Suspend the process:

```
kill -STOP $PID
```

Check its state:

```
ps -p $PID -o pid,stat,comm
```

You should see state `T`, meaning stopped.

Resume it:

```
kill -CONT $PID
```

Check again. You should now see state `S`, meaning sleeping, assuming the sleep duration hasn't expired.

Finally, terminate it:

```
kill -TERM $PID
```

One process — your shell — has requested changes to another process through signals.

## **7. Comparing communication mechanisms**

|Mechanism|Shares memory?|Main purpose|
|---|---|---|
|Pipe|No|Stream data|
|Named pipe|No|Local process communication|
|Socket|No|Local or network communication|
|Shared memory|Yes|Efficient shared data access|
|Message queue|No direct sharing|Exchange messages|
|Signal|No|Event notification|

## **8. Brief mapping to Java and Node.js**

|IPC concept|Java|Node.js|
|---|---|---|
|Create child processes|`ProcessBuilder`|`child_process`|
|Pipes|Process input/output streams|`stdin`, `stdout`|
|Sockets|`Socket`, `ServerSocket`|`net` module|
|Message passing|Streams, sockets or messaging libraries|`child_process.fork()` IPC channel|
|Signals|Process termination APIs|`process.kill()`|

For example, when Node.js creates another Node.js process using `child_process.fork()`, it can communicate through an IPC channel.

```
const { fork } = require("node:child_process");

const child = fork("./worker.js");

child.send({ task: "generateReport" });

child.on("message", message => {
    console.log(message);
});
```

The child is a separate process, not a thread. It has its own PID and JavaScript heap.

The communication happens through IPC.

We will revisit this distinction in our final phase.

## **9. Quick understanding check**

**1****.** **When you execute ls | wc -l, how do the processes communicate?**

Shared global variables
A pipe
A mutex

**2****.** **Can two separate processes explicitly share a memory region?**

Yes
No

**3****.** **Can shared memory between processes introduce race conditions?**

Yes
No

**4****.** **When Node.js communicates with a database through TCP, is it directly accessing the database process's memory?**

Yes
No

## **What you should remember**

- Processes normally have isolated memory.
    
- IPC allows separate processes to communicate.
    
- Pipes and sockets transfer data between processes.
    
- Shared memory allows explicit memory sharing but requires coordination.
    
- Signals allow processes to receive event notifications.
    

## **Our progress**

Phase 5 — Thread coordination and communication · 7/8 topics completed

Race conditions and critical sections

Thread safety

Mutex and locks

Atomic operations

Semaphores

Deadlocks

Inter-process communication (IPC)

Process vs thread — when to use which?

**Next lesson — Process vs thread: when to use which?**

This will be our final general lesson on processes and threads. We will consolidate everything we have learned, compare their advantages and disadvantages, and understand when to choose multiple processes over multiple threads.

After that, we enter Phase 6, where we finally connect everything together in Java and Node.js.

# **Lesson 19 — Process vs thread: when to use which?**

Phase 5 — Thread coordination and communication · Final topic

We have learned about processes, threads, memory, scheduling, synchronization and communication individually.

Today, we will bring those concepts together and understand why an application might choose multiple processes instead of multiple threads, or vice versa.

This is our final general lesson before mapping everything to Java and Node.js.

## **1. Two different execution models**

Imagine an application that needs to perform three independent tasks.

**Multiple processes**

Three processes, independent address spaces.

**Multiple threads**

One process, three threads sharing an address space.

Both models can achieve concurrency and parallelism.

The primary difference is **resource sharing and isolation**, not whether they can execute simultaneously.

## **2. Complete comparison**

You should now recognize almost every concept in this table.

|Property|Process|Thread|
|---|---|---|
|Identification|PID|TID|
|Memory|Separate address space|Shared process address space|
|Stack|Contains thread stacks|Individual stack|
|Creation cost|Generally higher|Generally lower|
|Memory overhead|Generally higher|Generally lower|
|Communication|IPC|Shared memory or message passing|
|Isolation|Stronger|Weaker|
|Synchronization|Needed for shared resources|Needed for shared mutable data|
|Parallel execution|Possible|Possible|
|CPU scheduling|Through its threads|Individually scheduled|
|Failure isolation|Generally better|Generally weaker|

Neither is universally better. They solve different problems.

## **3. Memory isolation and failure**

This is one of the biggest reasons to choose separate processes.

Imagine three workers executing independent tasks. One worker encounters a fatal native memory error.

**Failure isolation simulation**

Multiple processesMultiple threads

**Process** **1**

PID 5000

Running

**Process** **2**

PID 5001

Running

**Process** **3**

PID 5002

Running

All three workers are currently operating normally.

Simulate fatal error in worker 2

An important distinction: not every thread error crashes the entire process. For example, an uncaught Java exception can terminate an individual thread without terminating the JVM.

But a fatal process-level error can affect every thread belonging to that process.

## **4. Communication and resource sharing**

Suppose three workers need to access a shared cache.

With multiple threads, they can access an ordinary shared object in memory, provided the runtime permits it.

With multiple processes, each process normally has its own copy of the object. They need IPC, explicit shared memory or an external shared resource.

**Threads**

Direct access, with synchronization where needed.

**Processes**

Communication through sockets or another IPC mechanism.

This explains why an in-memory cache in one application instance is not automatically available to other instances.

It also explains why distributed applications frequently use external caches.

## **5. Practical: Observe both models in Linux**

We will use Node.js to create two equivalent examples. One uses multiple processes, and the other uses multiple threads.

### **Experiment A — Multiple processes**

Create `processes.js`:

```
const { fork } = require("node:child_process");

if (process.argv[2] === "child") {
    console.log("Child PID:", process.pid);
    setTimeout(() => {}, 30000);
} else {
    console.log("Parent PID:", process.pid);

    fork(__filename, ["child"]);
    fork(__filename, ["child"]);
}
```

Run:

```
node processes.js
```

Example output:

```
Parent PID: 85000
Child PID: 85001
Child PID: 85002
```

In another terminal:

```
pstree -p 85000
```

Replace the PID with your actual parent PID.

You will observe three separate Node.js processes, each potentially containing several internal runtime threads.

### **Experiment B — Multiple threads**

Create `threads.js`:

```
const {
    Worker,
    isMainThread,
    threadId
} = require("node:worker_threads");

if (isMainThread) {
    console.log("Main PID:", process.pid);

    new Worker(__filename);
    new Worker(__filename);
} else {
    console.log("PID:", process.pid, "Worker:", threadId);

    setTimeout(() => {}, 30000);
}
```

Run:

```
node threads.js
```

Example output:

```
Main PID: 86000
PID: 86000 Worker: 1
PID: 86000 Worker: 2
```

Inspect it:

```
ps -T -p 86000
```

This time, there is only one process, but additional threads exist inside it.

Note that Node.js `threadId` is a runtime-level identifier, not the Linux TID displayed by `ps`.

Both examples terminate automatically after approximately 30 seconds.

## **6. When should you choose which?**

|Scenario|Suitable approach|
|---|---|
|Multiple workers frequently accessing shared objects|Threads|
|Independent services with separate responsibilities|Processes|
|Stronger failure isolation|Processes|
|Parallel computation on shared data|Threads|
|Running another executable|Processes|
|Reusing workers for frequent small tasks|Thread pool|
|Running multiple isolated application instances|Processes|
|Managing thousands of waiting network operations|Asynchronous I/O, virtual threads or another suitable concurrency model|

Notice that CPU-bound work does not automatically mean threads, and I/O-bound work does not automatically mean processes.

The choice depends on memory sharing, isolation, communication costs and the execution model.

## **7. Can processes and threads be used together?**

Yes. In fact, this is extremely common.

Multiple processes provide isolation, while multiple threads within each process provide additional execution capacity.

This is a simplified model of how many modern applications operate.

You do not necessarily have to choose exclusively between processes and threads.

# **We have completed the general theory**

We now have enough knowledge of Linux processes and threads to understand how modern programming runtimes work.

**Phase 1 — Process fundamentals**

PID, PPID, process hierarchy, memory isolation

**Phase 2 — Thread fundamentals**

TID, stack, heap, shared memory

**Phase 3 — CPU and execution concepts**

Scheduling, context switching, concurrency, parallelism

**Phase 4 — Thread behaviour and execution**

Blocking, asynchronous execution, I/O, thread pools

**Phase 5 — Thread coordination and communication**

Race conditions, locks, atomics, semaphores, deadlocks, IPC

**Phase 6 — Java and Node.js mapping**

Remaining — final phase
5 of 6 phases completed

## **Phase 6 — What remains**

|Lesson|Topic|
|---|---|
|20|Node.js process architecture and internal threads|
|21|Node.js event loop and libuv|
|22|Node.js worker threads, child processes and cluster|
|23|Java JVM process architecture and platform threads|
|24|Java executors, thread pools and CompletableFuture|
|25|Java virtual threads|
|26|Java vs Node.js execution models — final comparison|

We will not study Java or Node.js as entire technologies. We will specifically map everything we have learned about processes and threads to their runtime behaviour.

**Next lesson — Node.js process architecture.**

Remember your original terminal output containing `MainThread`, `V8Worker` and `SignalInspector`? We are finally ready to understand why those threads exist, what they do, and why Node.js is described as single-threaded despite having multiple Linux threads.

# **Lesson 20 — Node.js process architecture**

Phase 6 — Java and Node.js mapping · Lesson 1 of 7

We have finally reached the stage where our knowledge of Linux processes and threads comes together.

Today, we will answer one fundamental question:

**If Node.js is single-threaded, why does Linux show multiple threads when we run a Node.js application?**

## **1. What happens when you execute a Node.js application?**

```
node app.js
```

Linux creates a process to run the Node.js executable. Inside that process, Node.js initializes several components.

Simplified Node.js architecture. These components are part of the same process, not separate processes.

For now, you need to understand only three components.

|Component|Responsibility|
|---|---|
|Node.js|Provides runtime APIs such as HTTP, filesystem and networking|
|V8|Executes JavaScript and manages JavaScript memory|
|libuv|Provides the event loop, asynchronous I/O infrastructure and a native thread pool|

V8 is the JavaScript engine. Node.js is the runtime that provides the environment in which your JavaScript application runs.

## **2. Revisiting your original Linux output**

Remember the output you shared in Lesson 3?

|PID|SPID|CMD|
|---|---|---|
|82365|82365|MainThread|
|82365|82366|MainThread|
|82365|82367|V8Worker|
|82365|82368|V8Worker|
|82365|82369|V8Worker|
|82365|82370|V8Worker|
|82365|82371|SignalInspector|

At that time, we only understood that there was one process containing seven threads.

Now we can understand their general responsibilities.

|Thread|Responsibility|
|---|---|
|Main thread (82365)|Ordinary JavaScript execution and the main event loop|
|Internal runtime thread (82366)|Runtime support, likely delayed-task scheduling|
|V8Worker threads|Background compilation, garbage collection and other engine tasks|
|SignalInspector|Inspector-related signal handling|

The exact responsibilities and number of internal threads depend on the Node.js version and configuration.

**The V8 worker threads are not the same as the libuv thread pool.** This distinction is important.

## **3. Is Node.js actually single-threaded?**

There are two different perspectives.

|Perspective|Single-threaded?|
|---|---|
|Entire Node.js process|No|
|Ordinary JavaScript execution in the main environment|Yes|
|V8 engine internals|No|
|Native background operations|No|
|JavaScript with explicit worker threads|No|

So when someone says Node.js is single-threaded, they generally mean that ordinary application JavaScript executes on one main thread by default.

They are not saying the entire operating system process contains only one thread.

## **4. Practical — Observe Node.js creating more threads**

This is today's most important experiment.

### **Experiment A — Start an idle Node.js process**

```
node -e 'setInterval(() => {}, 1000)' &
NODE_PID=$!
```

Inspect its threads:

```
ps -T -p $NODE_PID
```

Count them:

```
grep Threads /proc/$NODE_PID/status
```

You may see seven threads, as you did previously.

Now terminate the process:

```
kill $NODE_PID
```

### **Experiment B — Perform an asynchronous filesystem operation**

```
node -e '
const fs = require("fs");

fs.readFile("/etc/hosts", () => {
    console.log("File read completed");
});

setInterval(() => {}, 1000);
' &

NODE_PID=$!
```

Wait until the file-read message appears, then run:

```
ps -T -p $NODE_PID
```

```
grep Threads /proc/$NODE_PID/status
```

You may now see approximately eleven threads.

**Expected thread count comparison**

Illustrative results based on your previous seven-thread baseline.

Before filesystem operation

7 threads

After filesystem operation

7 threads

+4 threads

■ Existing runtime threads■ libuv thread pool

Why did four additional threads appear?

Because libuv normally initializes its thread pool when an operation first requires it. Its default pool size is four.

Even after the file has been read, the workers remain available for future tasks.

Remember our lesson on reusable thread pools? This is a real implementation of that concept.

Clean up:

```
kill $NODE_PID
```

### **Experiment C — Change the thread pool size**

```
UV_THREADPOOL_SIZE=8 node -e '
require("fs").readFile("/etc/hosts", () => {
    console.log("File read completed");
});

setInterval(() => {}, 1000);
' &

NODE_PID=$!
```

After the file-read message appears:

```
grep Threads /proc/$NODE_PID/status
```

You may now see approximately fifteen threads.

|Experiment|Existing threads|libuv workers|Expected total|
|---|---|---|---|
|A — Idle|7|0|7|
|B — Default pool|7|4|11|
|C — Enlarged pool|7|8|15|

These counts are illustrative. Your actual Node.js version may initialize additional threads or initialize them at different times.

Finally:

```
kill $NODE_PID
```

## **5. Which operations use which threads?**

This is where things start becoming clearer.

|Operation|Where it generally executes|
|---|---|
|JavaScript `for` loop|Main JavaScript thread|
|Express or NestJS controller|Main JavaScript thread|
|Promise callback|Main JavaScript thread|
|`setTimeout()` callback|Main JavaScript thread|
|Asynchronous `fs.readFile()`|libuv thread pool for filesystem work|
|Asynchronous `crypto.pbkdf2()`|libuv thread pool|
|Network socket I/O|OS-managed I/O and event loop|
|Garbage collection|Main thread and V8 background threads|
|Explicit `new Worker()`|Additional JavaScript execution thread|

For asynchronous filesystem operations, the filesystem work generally happens in the pool, but the JavaScript callback executes on the main JavaScript thread.

## **6. Does increasing the libuv pool make JavaScript faster?**

Consider this code:

```
for (let i = 0; i < 1e9; i++) {
    // Perform computation
}
```

Would increasing the libuv pool from four to eight threads make this loop execute in parallel?

**No.**

The loop still executes on the main JavaScript thread.

The libuv workers do not automatically take portions of your JavaScript code and execute them.

**Node.js thread pool simulator**

4 workers8 workers12 workers

**Main JavaScript thread**

Busy executing heavy JavaScript loop

libuv thread pool
Worker 1

Idle

Worker 2

Idle

Worker 3

Idle

Worker 4

Idle

Increasing the pool to 4 workers does not distribute the JavaScript loop across those workers. The main thread remains occupied.

To execute arbitrary JavaScript computation in parallel, we need mechanisms such as Node.js worker threads or separate processes.

We will cover those in Lesson 22.

## **7. Mapping our previous knowledge**

Notice how many concepts we already understand.

|What we learned earlier|Where it appears in Node.js|
|---|---|
|Process|Running `node app.js`|
|PID|`process.pid`|
|Main thread|Ordinary JavaScript execution|
|Native threads|V8 and libuv workers|
|Thread pool|libuv reusable workers|
|Sleeping threads|Idle background workers|
|CPU-bound work|Heavy JavaScript computation|
|I/O-bound work|Filesystem and network operations|
|Shared address space|Native threads within the Node.js process|
|IPC|Communication with child processes|
|Parallelism|Worker threads and multiple processes|

This is why we studied the general concepts first. Node.js is no longer a completely new subject. It is a practical implementation of many concepts we already know.

## **Quick understanding check**

**1****.** **Does a normal Node.js process contain only one Linux thread?**

Yes
No

**2****.** **Are V8 background workers and libuv thread pool workers the same?**

Yes
No

**3****.** **Does increasing UV_THREADPOOL_SIZE make an ordinary JavaScript loop execute in parallel?**

Yes
No

**4****.** **Where does the JavaScript callback of fs.readFile() normally execute?**

Main JavaScript thread
libuv worker thread
A separate process

## **Our progress**

Phase 6 — Java and Node.js mapping · 1/7 lessons completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

**Next lesson — Node.js event loop and libuv.**

We will understand how the main thread, libuv workers and Linux cooperate to execute asynchronous operations. We will focus on where the work happens, which thread waits, and how execution returns to your JavaScript code, rather than memorizing every internal event loop phase.

# **Lesson 21 — Node.js event loop and libuv**

Phase 6 — Java and Node.js mapping · Lesson 2 of 7

In our previous lesson, we learned that Node.js contains multiple native threads, even though ordinary JavaScript executes on a single main thread.

Today, we will understand how those threads cooperate and how Node.js handles multiple ongoing operations without blocking its main thread.

## **1. What is the event loop?**

The event loop is a mechanism that allows Node.js to coordinate asynchronous operations and execute their associated callbacks when they are ready.

**The event loop is not a separate thread.** In a normal Node.js application, it runs on the main thread.

Consider:

```
console.log("Start");

setTimeout(() => {
    console.log("Timer completed");
}, 3000);

console.log("End");
```

Output:

```
Start
End
Timer completed
```

The main thread registers the timer and continues executing. It doesn't remain blocked for three seconds.

When the timer becomes due, the event loop can execute its callback.

## **2. How does everything work together?**

There are four components you need to understand.

Conceptual architecture showing the two main paths for asynchronous I/O. The Linux kernel is external to the userspace Node.js process.

|Component|Responsibility|
|---|---|
|Call stack|Maintains currently executing JavaScript functions|
|Event loop|Coordinates events and callback execution|
|libuv thread pool|Performs certain native operations using reusable threads|
|Linux kernel|Manages system resources and I/O readiness|

Now comes the most important distinction in this lesson.

**Not every asynchronous operation is delegated to the thread pool.**

## **3. Two different types of asynchronous I/O**

### **Case A — Reading a file**

```
const fs = require("fs");

fs.readFile("data.txt", (err, data) => {
    console.log(data);
});
```

Node.js generally uses the libuv thread pool for asynchronous filesystem operations.

A worker performs the filesystem work. Once the operation completes, the associated JavaScript callback can execute on the main thread.

### **Case B — Making a network request**

```
fetch("https://example.com")
    .then(response => response.text())
    .then(data => console.log(data));
```

For established network socket I/O, Node.js generally relies on Linux's event notification mechanism rather than assigning a dedicated thread to each request.

Remember `epoll` from Lesson 10? This is where that knowledge becomes useful.

**Asynchronous I/O simulation**

Filesystem I/ONetwork I/O
Step 1 of 5

**Main JavaScript thread**

Initiating operation

**Thread pool**

Idle

**Linux I/O**

Provides filesystem services

Main thread calls fs.readFile().

PreviousNext step
Simplified execution model. Network requests may also involve DNS operations that use the thread pool.

Both operations are asynchronous from the perspective of your JavaScript code, but their underlying execution mechanisms differ.

## **4. Which operations use the libuv thread pool?**

|Operation|Execution mechanism|
|---|---|
|`fs.readFile()`|Thread pool|
|`fs.writeFile()`|Thread pool|
|`crypto.pbkdf2()`|Thread pool|
|`crypto.scrypt()`|Thread pool|
|Asynchronous zlib compression|Thread pool|
|`dns.lookup()`|Thread pool|
|`dns.resolve()`|Asynchronous network I/O|
|HTTP socket communication|OS-managed network I/O|
|`setTimeout()`|Event loop timer mechanism|
|Promise callbacks|Main JavaScript thread|
|Ordinary JavaScript calculations|Main JavaScript thread|

You don't need to memorize this table. Just understand that Node.js chooses different mechanisms depending on the operation.

## **5. Practical — Observe thread pool saturation**

Remember our lesson on thread pools? We learned that when all workers are occupied, additional tasks must wait.

Let's reproduce that in Node.js.

Create `pool.js`:

```
const crypto = require("node:crypto");

const start = Date.now();

for (let i = 1; i <= 8; i++) {
    crypto.pbkdf2(
        "password",
        "salt",
        1_000_000,
        64,
        "sha512",
        () => {
            console.log(
                `Task ${i}: ${Date.now() - start} ms`
            );
        }
    );
}
```

Run:

```
UV_THREADPOOL_SIZE=4 node pool.js
```

Possible output:

```
Task 2: 1020 ms
Task 1: 1035 ms
Task 4: 1040 ms
Task 3: 1050 ms

Task 5: 2030 ms
Task 7: 2040 ms
Task 6: 2050 ms
Task 8: 2060 ms
```

Notice that the tasks may finish in two groups because only four workers are available.

Now run:

```
UV_THREADPOOL_SIZE=8 node pool.js
```

All eight tasks can now be assigned to workers without waiting for a pool slot.

**Four workers vs eight workers**

Illustrates worker availability, not guaranteed execution timings. CPU contention can make individual tasks take longer.

Your actual results will differ. Since these are CPU-intensive cryptographic operations, increasing the pool size does not guarantee a proportional performance improvement.

## **6. What happens if the main thread is busy?**

Even if background workers complete their operations, their JavaScript callbacks still need the main thread.

Try this experiment.

Create `blocking.js`:

```
const fs = require("node:fs");

const start = Date.now();

fs.readFile("/etc/hosts", () => {
    console.log("File callback:", Date.now() - start, "ms");
});

setTimeout(() => {
    console.log("Timer callback:", Date.now() - start, "ms");
}, 1000);

while (Date.now() - start < 5000) {
    // Intentionally occupy the main thread
}

console.log("Loop finished");
```

Run:

```
node blocking.js
```

Possible output:

```
Loop finished
Timer callback: 5005 ms
File callback: 5006 ms
```

The callback order may vary, but neither callback can execute while the main thread is occupied by the loop.

Illustrative timeline assuming the file operation completes quickly.

This is called **event loop blocking**.

The background operation may have finished, but the main thread is unavailable to execute its callback.

This also explains why `setTimeout(fn, 1000)` does not guarantee that the function executes exactly after one second.

## **7. Does the event loop continuously consume CPU?**

No. When there is no JavaScript work ready to execute, the event loop can wait inside the operating system.

Remember our earlier `strace` experiment?

```
strace -e trace=epoll_wait,epoll_pwait,epoll_pwait2 \
node -e 'setTimeout(() => console.log("Done"), 3000)'
```

The main thread can sleep while waiting for an event or timer deadline.

This connects several concepts we have already studied:

|Linux concept|Node.js behaviour|
|---|---|
|Sleeping thread|Idle event loop waiting for events|
|Runnable thread|Event loop thread eligible for CPU time|
|Thread pool|libuv background workers|
|Blocking|Main thread occupied or waiting synchronously|
|Non-blocking I/O|Network socket operations|
|Concurrency|Multiple pending asynchronous operations|
|Parallelism|Multiple native workers executing simultaneously|

## **8. What about async/await?**

Consider:

```
async function getData() {
    const data = await fetch(url);

    console.log(data);
}
```

When `await` encounters a pending promise, it suspends the execution of that asynchronous function, not the entire main thread.

The main thread can execute other JavaScript while the promise is pending.

When the promise settles, the function's continuation is scheduled as a microtask and can execute on the JavaScript thread.

**Suspending a function is different from blocking a thread.**

That distinction alone explains a significant part of Node.js's execution model.

## **Quick understanding check**

**1****.** **Does the main Node.js event loop run on a separate dedicated thread?**

Yes
No

**2****.** **Do 1,000 pending network requests necessarily require 1,000 libuv worker threads?**

Yes
No

**3****.** **A libuv worker completes a file operation while the main thread is busy. Can its JavaScript callback execute immediately?**

Yes
No

**4****.** **Does awaiting a pending promise block the entire JavaScript thread?**

Yes
No

## **What you should remember**

- The main event loop runs on the main JavaScript thread.
    
- Not every asynchronous operation uses a background thread.
    
- The libuv thread pool executes certain native operations.
    
- Network I/O generally relies on operating system event notifications.
    
- JavaScript callbacks require an available JavaScript execution thread.
    
- `await` can suspend a function without blocking its thread.
    

I have intentionally skipped the detailed event loop phases, microtask ordering and `process.nextTick()` internals. Those are useful for deeper Node.js study, but unnecessary for our current processes and threads learning objective.

## **Our progress**

Phase 6 — Java and Node.js mapping · 2/7 lessons completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

**Next lesson — Node.js worker threads, child processes and cluster.**

We will understand three different ways of utilizing multiple CPU cores in Node.js, how their memory and communication models differ, and when each is appropriate.

That will complete our Node.js mapping before we move to Java.

# **Lesson 22 — Node.js worker threads, child processes and cluster**

Phase 6 — Java and Node.js mapping · Lesson 3 of 7

We already know that ordinary JavaScript executes on the main thread in Node.js.

But your machine has six physical cores and twelve logical CPUs. How can Node.js utilize more of that computing capacity for application JavaScript?

Node.js provides three important mechanisms:

- `worker_threads`
    
- `child_process`
    
- `cluster`
    

These are practical implementations of the processes, threads and IPC concepts we have already learned.

## **1. The big picture**

Internal runtime threads are omitted for simplicity.

Worker threads add JavaScript execution threads within a process. Child processes and cluster workers create entirely separate processes.

## **2. Worker threads**

Worker threads allow multiple threads to execute JavaScript independently within the same Node.js process.

Each worker has its own:

- JavaScript execution stack.
    
- V8 isolate and JavaScript heap.
    
- Event loop.
    
- JavaScript execution environment.
    

However, they belong to the same operating system process.

### **But didn't we learn that threads share heap memory?**

Yes, native threads share the process's address space.

However, Node.js deliberately gives each JavaScript worker its own V8 isolate and JavaScript heap.

Ordinary JavaScript objects are therefore not automatically shared between workers.

This is an important distinction between **operating system memory sharing and programming runtime memory sharing**.

### **Practical: Create a worker thread**

Create `worker.js`:

```
const { parentPort } = require("node:worker_threads");

let sum = 0;

for (let i = 0; i < 500_000_000; i++) {
    sum += i % 100;
}

parentPort.postMessage(sum);
```

Create `main.js`:

```
const { Worker } = require("node:worker_threads");

console.log("Main PID:", process.pid);

const worker = new Worker("./worker.js");

worker.on("message", result => {
    console.log("Worker result:", result);
});

worker.on("error", console.error);

console.log("Main thread can continue");
```

Run:

```
node main.js
```

Expected output:

```
Main PID: 85000
Main thread can continue
Worker result: 24750000000
```

The heavy calculation executes on another JavaScript thread. The main thread remains available to execute other work.

This is different from simply adding `async` to a CPU-intensive function.

## **3. How do worker threads communicate?**

Node.js provides three primary approaches.

|Mechanism|Behaviour|
|---|---|
|`postMessage()`|Sends values, normally using structured cloning|
|Transferable objects|Transfers ownership of supported resources, such as an `ArrayBuffer`|
|`SharedArrayBuffer`|Allows explicit sharing of memory|

Remember our lessons on race conditions and atomic operations?

When workers use `SharedArrayBuffer`, they may need `Atomics` to safely coordinate concurrent updates.

Ordinary message passing avoids directly sharing mutable JavaScript objects.

## **4. Child processes**

A child process is an entirely separate operating system process created by another process.

Node.js provides the `child_process` module for this purpose.

|Method|Purpose|
|---|---|
|`spawn()`|Starts an external command with streaming input/output|
|`exec()`|Executes a command through a shell and buffers its output|
|`execFile()`|Executes a file directly by default|
|`fork()`|Starts another Node.js process with an IPC channel|

Node.js `fork()` is a specialized process creation API. It is not simply the Linux `fork()` system call exposed to JavaScript.

### **Practical: Create a child process**

Create `child.js`:

```
console.log("Child PID:", process.pid);

process.on("message", message => {
    process.send({
        result: message.number * 2
    });

    process.disconnect();
});
```

Create `parent.js`:

```
const { fork } = require("node:child_process");

console.log("Parent PID:", process.pid);

const child = fork("./child.js");

child.send({ number: 10 });

child.on("message", message => {
    console.log(message);
});
```

Run:

```
node parent.js
```

Expected output:

```
Parent PID: 85000
Child PID: 85001
{ result: 20 }
```

Notice the different PIDs.

Both processes have their own Node.js runtime, memory, V8 engine and internal threads.

They communicate through IPC, just as we learned in Lesson 18.

## **5. Worker threads vs child processes**

Worker threadsChild processes

|   |   |
|---|---|
|Operating system processes|**1**|
|JavaScript execution threads|**2**|
|Address space|**Shared native address space**|
|JS heaps|**Separate**|
|Failure isolation|**Weaker**|
|Typical overhead|**Lower**|

Both approaches can utilize multiple CPU cores. Their main differences are isolation, communication and resource overhead.

## **6. What is cluster?**

Cluster is a Node.js module that allows multiple Node.js processes to share a server port and handle incoming connections.

**Cluster workers are processes, not threads.**

Imagine four Node.js application processes listening through a shared server port.

Simplified cluster connection distribution using the default round-robin scheduling approach on Linux.

Each worker has its own JavaScript main thread and event loop.

This means four workers can execute application JavaScript in parallel when sufficient CPU resources are available.

### **Practical: Create a clustered server**

Create `cluster.js`:

```
const cluster = require("node:cluster");
const http = require("node:http");

if (cluster.isPrimary) {

    console.log("Primary PID:", process.pid);

    for (let i = 0; i < 4; i++) {
        cluster.fork();
    }

} else {

    http.createServer((req, res) => {
        res.end(`Handled by PID: ${process.pid}\n`);
    }).listen(3000);

    console.log("Worker PID:", process.pid);
}
```

Run:

```
node cluster.js
```

Open another terminal:

```
for i in {1..8}; do
    curl -s http://localhost:3000
done
```

Possible output:

```
Handled by PID: 85001
Handled by PID: 85002
Handled by PID: 85003
Handled by PID: 85004
Handled by PID: 85001
Handled by PID: 85002
Handled by PID: 85003
Handled by PID: 85004
```

The exact distribution may differ.

Inspect the process hierarchy using the primary PID:

```
pstree -p 85000
```

You will find five Node.js processes: one primary and four workers, each containing its own internal threads.

Press `Ctrl+C` in the original terminal when finished.

## **7. An important consequence of clustering**

Suppose your application contains:

```
let requestCount = 0;
```

And every incoming request executes:

```
requestCount++;
```

Do all cluster workers share that counter?

No. They are separate processes.

**Cluster memory simulation**

Send requests to different worker processes.

**Worker** **1**

PID: 5001Local requestCount

# **0**

Send request

**Worker** **2**

PID: 5002Local requestCount

# **0**

Send request

**Worker** **3**

PID: 5003Local requestCount

# **0**

Send request

**Worker** **4**

PID: 5004Local requestCount

# **0**

Send request
Total requests across all processes

# **0**

Reset

Each process maintains its own counter. No individual worker automatically knows the combined total.

This is why application instances cannot automatically share in-memory sessions, caches, counters or locks.

If shared state is required, you need an appropriate communication mechanism or an external resource such as Redis or a database.

This is simply process memory isolation applied to a real application.

## **8. Don't confuse these four mechanisms**

|Property|libuv pool|Worker threads|Child processes|Cluster|
|---|---|---|---|---|
|Creates native threads|Yes|Yes|Separate processes|Separate processes|
|Executes arbitrary JS|No|Yes|Yes, for Node children|Yes|
|Same PID|Yes|Yes|No|No|
|Separate JS heaps|Not applicable|Yes|Yes|Yes|
|Parallel computation|Native tasks|Yes|Yes|Yes|
|Main purpose|Native background operations|Parallel JS tasks|Independent execution|Multiple server instances|

## **9. When should you use each?**

|Situation|Suitable mechanism|
|---|---|
|Reading files asynchronously|Built-in asynchronous APIs and libuv|
|Making HTTP or database requests|Asynchronous network I/O|
|Heavy JavaScript calculations|Worker threads|
|Executing FFmpeg or another external program|Child process|
|Running isolated Node.js services|Separate processes|
|Running multiple HTTP server instances on a shared port|Cluster|
|Frequently executing CPU-intensive JavaScript tasks|Reusable worker thread pool|

For modern deployments, multiple Node.js processes can also be managed through external process managers, containers or orchestration systems. Cluster is one option, not a mandatory architecture.

## **Quick understanding check**

**Assessment**

0/5 correct

**1****.** **Does a Node.js worker thread have a separate PID?**

Yes
No

**2****.** **Do cluster workers automatically share JavaScript variables?**

Yes
No

**3****.** **Which mechanism is suitable for executing an external Linux executable?**

Worker threads
Child processes
Promise.all()

**4****.** **Does the libuv thread pool execute arbitrary JavaScript functions?**

Yes
No

**5****.** **Can two Node.js worker threads execute JavaScript simultaneously on separate CPU cores?**

Yes
No

## **What you should remember**

**Worker threads** provide additional JavaScript execution threads within one process.

**Child processes** provide independent execution environments with separate memory.

**Cluster** provides multiple Node.js server processes that can share a listening port.

All three are implementations of the fundamental operating system concepts we have already studied.

## **Our progress**

Phases 1–5 completed · Final phase in progressPhase 6 — Java and Node.js mapping · 3/7 completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

We have now completed our Node.js mapping. I have intentionally excluded detailed cluster deployment configuration and worker pool implementation because our objective is understanding processes and threads.

**Next lesson — Java JVM process architecture and platform threads.**

We will observe a running JVM in Linux, understand how Java threads map to native Linux threads, explore JVM internal threads and compare Java's shared heap model with Node.js's isolated JavaScript heaps.

# **Lesson 23 — Java JVM architecture and platform threads**

Phase 6 — Java and Node.js mapping · Lesson 4 of 7

We have completed our Node.js mapping. Now let's understand how Java implements the same operating system concepts.

The most important difference we will explore today is that **Java platform threads can execute application code in parallel while sharing ordinary Java objects.**

## **1. What happens when you run a Java application?**

```
java -jar application.jar
```

Linux starts a process running the Java Virtual Machine (JVM).

The JVM provides the execution environment for your Java application, manages memory, executes bytecode and manages threads.

Simplified JVM process architecture using platform threads.

Just like Node.js, a JVM process contains application threads and internal runtime threads.

## **2. JVM vs Node.js runtime**

We can already establish some similarities.

|Component|Node.js|Java|
|---|---|---|
|Runtime|Node.js|JVM|
|Code execution|V8 engine|JVM execution engine|
|Memory management|V8|JVM|
|Garbage collection|V8 GC|JVM GC|
|Internal background threads|Yes|Yes|
|Application multithreading|Explicit worker threads|Platform threads and virtual threads|

Both runtimes are ultimately operating system processes managed by Linux.

## **3. What is a Java platform thread?**

A Java platform thread is a Java thread backed by an operating system thread.

On modern HotSpot JVMs running on Linux, platform threads generally have a **1:1 mapping to native operating system threads.**

When you execute:

```
Thread t = new Thread(() -> {
    System.out.println("Working");
});

t.start();
```

The JVM creates and starts a native thread, which Linux can schedule independently.

Linux schedules these threads just like the other native threads we observed throughout our lessons.

Java virtual threads work differently, but we will cover them separately.

## **4. Practical — Observe JVM threads in Linux**

Create a file named `JavaThreads.java`:

```
public class JavaThreads {

    public static void main(String[] args)
            throws InterruptedException {

        System.out.println(
            "Process PID: " + ProcessHandle.current().pid()
        );

        Thread.sleep(60000);
    }
}
```

Compile and run:

```
javac JavaThreads.java
java JavaThreads
```

Example output:

```
Process PID: 85000
```

Open another terminal and execute:

```
ps -T -p 85000 -o pid,tid,stat,comm
```

Replace `85000` with your actual PID.

You may see something similar to:

```
  PID   TID STAT COMMAND
85000 85000 Sl   java
85000 85001 Sl   java
85000 85002 Sl   GC Thread#0
85000 85003 Sl   G1 Main Marker
85000 85004 Sl   G1 Conc#0
85000 85005 Sl   VM Thread
85000 85006 Sl   Reference Handl
85000 85007 Sl   Finalizer
85000 85008 Sl   Signal Dispatch
85000 85009 Sl   C2 CompilerThre
85000 85010 Sl   C1 CompilerThre
85000 85011 Sl   Common-Cleaner
...
```

The exact output depends on your Java version, JVM configuration and garbage collector.

Notice that you haven't explicitly created any additional application threads, yet the JVM already contains multiple native threads.

This is similar to what we observed with Node.js.

### **What are these internal threads?**

|Thread|General responsibility|
|---|---|
|Main application thread|Executes your `main()` method|
|GC threads|Garbage collection|
|C1/C2 compiler threads|Compile frequently executed Java code into native machine code|
|VM Thread|Coordinates certain internal JVM operations|
|Signal Dispatcher|Handles certain operating system signals|
|Reference Handler|Processes Java reference objects|
|Common-Cleaner|Supports resource cleanup|

You don't need to memorize these names. The important thing is that the JVM performs various runtime operations using additional threads.

One interesting difference: on HotSpot Linux, the Java application thread named `main` may not be the original Linux thread-group leader. The Java launcher can start the JVM on another native thread.

So don't assume that the Java main thread must always have its TID equal to the PID.

## **5. Practical — Create additional Java threads**

Now modify the program:

```
public class JavaThreads {

    public static void main(String[] args)
            throws InterruptedException {

        System.out.println(
            "PID: " + ProcessHandle.current().pid()
        );

        Runnable task = () -> {
            try {
                System.out.println(
                    Thread.currentThread().getName()
                );

                Thread.sleep(60000);

            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        };

        Thread t1 = new Thread(task, "MyWorker-A");
        Thread t2 = new Thread(task, "MyWorker-B");

        t1.start();
        t2.start();

        t1.join();
        t2.join();
    }
}
```

Compile and run again:

```
javac JavaThreads.java
java JavaThreads
```

Inspect the process:

```
ps -T -p 85000 -o pid,tid,stat,comm
```

Use the new PID printed by the program.

You should now find additional threads resembling:

```
  PID   TID STAT COMMAND
85000 85021 Sl   MyWorker-A
85000 85022 Sl   MyWorker-B
```

Both threads have the same process PID but different native TIDs.

This is exactly the Linux multithreading model we learned in our earlier lessons.

## **6. Java thread ID vs Linux thread ID**

Consider:

```
System.out.println(Thread.currentThread().getId());
```

This returns a Java-level thread identifier, not necessarily the Linux TID. Modern Java versions also provide `threadId()`.

To see the relationship, use:

```
jstack 85000
```

Example thread dump:

```
"MyWorker-A" #21 prio=5
    tid=0x00007f3a...
    nid=0x14c1d
    waiting on condition

    java.lang.Thread.State: TIMED_WAITING
```

Focus on `nid`. In the usual HotSpot Linux thread dump, it represents the native thread identifier in hexadecimal.

Convert it to decimal:

```
printf '%d\n' 0x14c1d
```

Output:

```
85021
```

You can now match that Java thread with its Linux thread.

|Identifier|Meaning|
|---|---|
|PID|Entire JVM process identifier|
|Java thread ID|Identifier assigned by Java|
|Linux TID|Native operating system thread identifier|
|`nid` in HotSpot thread dump|Native thread identifier|

This is particularly useful when diagnosing high CPU usage in a Java application. You can identify a busy native thread using `top -H` and then locate its Java stack trace.

## **7. Java heap vs Node.js heap**

This is probably the most important difference between their threading models.

**Java platform threads**

Threads can directly access the same Java objects.

**Node.js worker threads**

Ordinary JavaScript objects are isolated between workers.

In Java, consider:

```
static int count = 0;

Thread t1 = new Thread(() -> count++);
Thread t2 = new Thread(() -> count++);
```

Both threads access the same variable.

In Node.js, creating two worker threads does not automatically give them access to the same ordinary JavaScript variable.

This explains why Java developers frequently encounter concepts such as:

- `synchronized`
    
- `ReentrantLock`
    
- `AtomicInteger`
    
- `ConcurrentHashMap`
    
- Thread-safe collections
    

We have already learned the fundamental reasons these mechanisms exist.

## **8. Java thread states vs Linux thread states**

Java provides its own thread states, which describe behaviour at the JVM level.

|Java thread state|Meaning|
|---|---|
|`NEW`|Created but not started|
|`RUNNABLE`|Executing or eligible for execution from the JVM's perspective|
|`BLOCKED`|Waiting to acquire an intrinsic monitor lock|
|`WAITING`|Waiting indefinitely for another action|
|`TIMED_WAITING`|Waiting for a specified duration|
|`TERMINATED`|Finished execution|

These are not exactly the same as Linux thread states.

For example, a Java thread blocked in native socket I/O may be reported as `RUNNABLE` by the JVM while Linux reports that native thread as sleeping.

The JVM and Linux describe execution from different perspectives.

### **Common Java operations and their effects**

|Operation|Typical Java thread state|
|---|---|
|`new Thread()`|NEW|
|Executing a calculation|RUNNABLE|
|`Thread.sleep(5000)`|TIMED_WAITING|
|`thread.join()`|WAITING, if the target is still alive|
|Waiting for a `synchronized` lock|BLOCKED|
|Finishing `run()`|TERMINATED|

Notice how all these states connect to concepts we have already covered.

## **9. How does this map to Spring Boot?**

Consider a traditional Spring MVC application using platform request threads.

Traditional synchronous Spring MVC request execution model.

Multiple request threads can execute methods on the same singleton service object concurrently.

Consider this service:

```
@Service
public class TransactionService {

    private int requestCount = 0;

    public void processTransaction() {
        requestCount++;
    }
}
```

This is potentially unsafe because multiple request threads can modify the same instance variable.

A Spring singleton bean is not automatically thread-safe.

This is why stateless services are generally preferable unless shared mutable state is deliberately managed.

## **10. Quick understanding check**

**Assessment**

0/5 correct

**1****.** **Does a JVM contain multiple native threads even when you haven't explicitly created any workers?**

Yes
No

**2****.** **Can two Java platform threads execute application code simultaneously on separate CPU cores?**

Yes
No

**3****.** **Do Java platform threads normally share the same Java heap?**

Yes
No

**4****.** **Is a Spring singleton bean automatically thread-safe?**

Yes
No

**5****.** **Is a Java thread ID necessarily the same as its Linux TID?**

Yes
No

## **What you should remember**

|Concept|Java implementation|
|---|---|
|Process|Running JVM|
|Native thread|Platform thread backing|
|Shared memory|Java heap|
|Independent execution|Individual thread stacks|
|Synchronization|Locks, monitors and atomics|
|Thread inspection|`jstack`, `ps -T`, `top -H`|
|Parallelism|Multiple runnable platform threads|

I have intentionally skipped JVM bytecode internals, garbage collection algorithms, class loaders and detailed JVM memory regions. They are separate topics and unnecessary for our current learning objective.

## **Our progress**

Phases 1–5 completed · Final phase in progressPhase 6 — Java and Node.js mapping · 4/7 completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

**Next lesson — Java executors, thread pools and CompletableFuture.**

We already understand thread pools theoretically. Next, we will map them to Java's `ExecutorService`, `Future` and `CompletableFuture`, understand which thread actually executes a task, and compare Java's asynchronous execution with Node.js promises.

Only three lessons remain in our entire processes and threads course.

# **Lesson 24 — Java executors, thread pools and CompletableFuture**

Phase 6 — Java and Node.js mapping · Lesson 5 of 7

We already understand how thread pools work from Lesson 12. Today, we will map that knowledge to Java.

Our main objective is to understand **which thread executes a task, which thread waits, and how Java manages asynchronous execution.**

## **1. Why do we need ExecutorService?**

We already know how to create a Java thread manually.

```
Thread thread = new Thread(() -> {
    System.out.println("Working");
});

thread.start();
```

But imagine receiving 1,000 tasks. Creating a new platform thread for every task may consume unnecessary resources.

Instead, Java provides `ExecutorService`.

```
ExecutorService executor =
    Executors.newFixedThreadPool(3);
```

We can now submit tasks without manually managing individual threads.

```
executor.submit(() -> {
    System.out.println("Working");
});
```

The executor manages the workers and assigns tasks to them.

Three reusable platform threads executing eight submitted tasks.

This is exactly the thread pool model we studied earlier.

## **2. Practical — Create a Java thread pool**

Create `ExecutorExample.java`:

```
import java.util.concurrent.*;

public class ExecutorExample {

    public static void main(String[] args) {

        ExecutorService executor =
            Executors.newFixedThreadPool(3);

        for (int i = 1; i <= 6; i++) {

            int taskId = i;

            executor.submit(() -> {
                System.out.println(
                    "Task " + taskId + " executed by " +
                    Thread.currentThread().getName()
                );

                try {
                    Thread.sleep(3000);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
        }

        executor.shutdown();
    }
}
```

Compile and execute:

```
javac ExecutorExample.java
java ExecutorExample
```

Possible output:

```
Task 1 executed by pool-1-thread-1
Task 2 executed by pool-1-thread-2
Task 3 executed by pool-1-thread-3

Task 4 executed by pool-1-thread-1
Task 5 executed by pool-1-thread-2
Task 6 executed by pool-1-thread-3
```

Notice that the thread names are reused.

Six tasks, three worker threads, one JVM process.

The program takes approximately six seconds because the tasks execute in two batches.

Also, `shutdown()` does not immediately terminate the workers. It stops accepting new tasks while allowing previously submitted tasks to finish.

## **3. Different types of executors**

Java provides several executor configurations.

|Executor|Behaviour|
|---|---|
|`newFixedThreadPool(4)`|Up to four reusable workers|
|`newSingleThreadExecutor()`|One worker executing tasks sequentially|
|`newCachedThreadPool()`|Creates workers as needed and reuses idle workers|
|`newScheduledThreadPool(4)`|Executes delayed or periodic tasks|
|`newVirtualThreadPerTaskExecutor()`|Creates a virtual thread per task, available since Java 21|

For now, focus on the fixed thread pool.

Be aware that fixed thread pools created through `Executors.newFixedThreadPool()` use an unbounded task queue. Cached thread pools can create very large numbers of platform threads.

Neither should be configured blindly in production.

## **4. What is a Future?**

When you submit a task, it may not complete immediately.

How do you obtain its result later?

Java provides a `Future`.

```
ExecutorService executor =
    Executors.newFixedThreadPool(2);

Future<Integer> future = executor.submit(() -> {
    Thread.sleep(3000);
    return 100;
});

System.out.println("Main thread continues");

Integer result = future.get();

System.out.println(result);

executor.shutdown();
```

The `submit()` operation returns a `Future` representing the pending result.

However, `future.get()` blocks the calling thread if the result is not ready.

**Future execution simulation**

Step 1/5

**Main thread**

Submitting task

**Worker thread**

Available

**Future**

## **Pending**

The main thread submits a task.
PreviousNext step

Remember Lesson 9 about synchronous and asynchronous execution?

Submitting the task is asynchronous, but waiting for its result using `get()` can be blocking.

## **5. What is CompletableFuture?**

`CompletableFuture` allows us to compose asynchronous operations and define what should happen when a result becomes available.

Instead of immediately blocking for the result, we can register a continuation.

```
CompletableFuture<Integer> future =
    CompletableFuture.supplyAsync(() -> {
        return 100;
    });

future.thenAccept(result -> {
    System.out.println(result);
});
```

This resembles JavaScript promises.

```
fetchData().then(result => {
    console.log(result);
});
```

However, their underlying thread execution models are different.

### **Important CompletableFuture methods**

|Method|Purpose|
|---|---|
|`runAsync()`|Execute an asynchronous task without a result|
|`supplyAsync()`|Execute an asynchronous task that returns a result|
|`thenApply()`|Transform a result|
|`thenAccept()`|Consume a result|
|`thenCompose()`|Chain another asynchronous operation|
|`allOf()`|Coordinate multiple futures|
|`join()`|Wait for and obtain the result|

You don't need to memorize every method. Our focus is thread behaviour.

## **6. Which thread executes CompletableFuture?**

This is the most important part of today's lesson.

Create `FutureExample.java`:

```
import java.util.concurrent.*;

public class FutureExample {

    public static void main(String[] args) {

        System.out.println(
            "Main: " + Thread.currentThread().getName()
        );

        CompletableFuture<Integer> future =
            CompletableFuture.supplyAsync(() -> {

                System.out.println(
                    "Task: " +
                    Thread.currentThread().getName()
                );

                return 100;
            });

        future.join();
    }
}
```

Run:

```
javac FutureExample.java
java FutureExample
```

Possible output:

```
Main: main
Task: ForkJoinPool.commonPool-worker-1
```

By default, `supplyAsync()` normally uses Java's shared `ForkJoinPool.commonPool()`.

The computation executes on another thread rather than the main thread.

### **Can we provide our own thread pool?**

Yes.

```
ExecutorService executor =
    Executors.newFixedThreadPool(4);

CompletableFuture<Integer> future =
    CompletableFuture.supplyAsync(() -> {
        return 100;
    }, executor);

System.out.println(future.join());

executor.shutdown();
```

Now the asynchronous task is submitted to our own executor.

This gives us greater control over worker availability and workload isolation.

## **7. thenApply() vs thenApplyAsync()**

Consider:

```
future.thenApply(result -> result * 2);
```

And:

```
future.thenApplyAsync(result -> result * 2);
```

They look similar, but their scheduling behaviour differs.

**thenApply()**

**thenApplyAsync()**

|Method|Execution behaviour|
|---|---|
|`thenApply()`|May execute on the completing thread or a caller thread|
|`thenApplyAsync()`|Schedules the continuation through an asynchronous execution facility|
|`thenApplyAsync(fn, executor)`|Schedules through the specified executor|

An asynchronous continuation is not guaranteed to use a different physical thread. An executor may reuse the same worker.

## **8. Java CompletableFuture vs Node.js Promise**

This is where our Node.js knowledge becomes useful.

### **Node.js**

```
async function calculate() {
    let sum = 0;

    for (let i = 0; i < 1e9; i++) {
        sum += i;
    }

    return sum;
}

calculate();
```

Despite the `async` keyword, the calculation executes on the main JavaScript thread.

### **Java**

```
CompletableFuture<Long> future =
    CompletableFuture.supplyAsync(() -> {

        long sum = 0;

        for (long i = 0; i < 1_000_000_000L; i++) {
            sum += i;
        }

        return sum;
    });
```

Here, the calculation is normally executed by a thread pool worker.

**Node.js async function**

**Main thread**

Busy calculating
Other JavaScript work waits

**Java supplyAsync()**

**Main thread**

Available

**Worker thread**

Busy calculating

|Property|Node.js Promise|Java CompletableFuture|
|---|---|---|
|Automatically creates a thread|No|No|
|Can represent a pending result|Yes|Yes|
|Default application callbacks|JavaScript thread|Depends on completion method|
|Explicit asynchronous computation|Worker threads for parallel JS|Executor workers|
|Waiting for a result|`await` suspends the function|`get()` or `join()` can block the thread|
|Shared application objects|Within the same isolate|Across Java threads|

**A Promise and a CompletableFuture both represent results, but they do not imply identical threading behaviour.**

## **9. What happens when the thread pool is exhausted?**

Imagine a Java executor with four platform threads. Each task performs a blocking database operation that takes two seconds.

**Java executor saturation simulator**

Platform worker threads

**4**

Submitted tasks

**12**

Thread 1

Occupied

Thread 2

Occupied

Thread 3

Occupied

Thread 4

Occupied

Assigned tasks

# **4**

Queued tasks

# **8**

Completion time

# **6****s**

Assumes equal two-second waiting tasks, sufficient database connections and negligible overhead.

Even though the worker threads may be sleeping while waiting for database responses, they remain occupied by their assigned tasks.

They cannot pick up new tasks until their current tasks finish.

This is an important limitation of traditional blocking platform-thread execution.

And it is one of the problems Java virtual threads aim to address.

## **10. Quick understanding check**

**Assessment**

0/5 correct

**1****.** **Does submitting six tasks to a fixed thread pool of three workers require six platform threads?**

Yes
No

**2****.** **Can Future.get() block the calling thread?**

Yes
No

**3****.** **Does CompletableFuture.supplyAsync() normally execute its task on an executor worker?**

Yes
No

**4****.** **Is a sleeping worker automatically available to execute another task in a traditional thread pool?**

Yes
No

**5****.** **Does JavaScript's async keyword automatically move computation to a background thread?**

Yes
No

## **What you should remember**

|Concept|Meaning|
|---|---|
|ExecutorService|Manages task execution|
|Thread pool|Reuses worker threads|
|Future|Represents a pending result|
|CompletableFuture|Supports asynchronous task composition|
|`get()` / `join()`|Can block the calling thread|
|`supplyAsync()`|Schedules computation through an executor|
|Pool saturation|All workers are occupied|

I have intentionally skipped detailed ForkJoinPool work-stealing algorithms, advanced executor configuration and CompletableFuture exception handling to keep our focus on processes and threads.

## **Our progress**

Phases 1–5 completed · Final phase in progressPhase 6 — Java and Node.js mapping · 5/7 completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

**Next lesson — Java virtual threads (Project Loom).**

This is particularly interesting because it challenges our earlier understanding of the 1:1 relationship between Java threads and Linux threads.

We will understand how Java can manage thousands of virtual threads using far fewer native threads, what carrier threads are, what happens during blocking I/O, and how this compares with Node.js's event-driven execution.

Only two lessons remain.

# **Lesson 25 — Java virtual threads (Project Loom)**

Phase 6 — Java and Node.js mapping · Lesson 6 of 7

Until now, we have understood that Java platform threads generally have a 1:1 relationship with Linux threads.

But what if Java could manage thousands of application threads without creating thousands of Linux threads?

That is exactly what **virtual threads**, officially introduced in Java 21, allow us to do.

## **1. The problem with platform threads**

Consider a Java application with 1,000 platform threads, each waiting for a database or network response.

Even though those threads are sleeping and consuming almost no CPU, they still occupy resources:

- Native thread stacks.
    
- Operating system thread structures.
    
- JVM thread management resources.
    
- Thread pool capacity.
    

Remember that a sleeping thread in a traditional thread pool cannot pick up another task until its current task finishes.

The problem here is not CPU consumption. It is the cost of maintaining large numbers of waiting threads.

## **2. What is a virtual thread?**

A virtual thread is a lightweight Java thread managed primarily by the JVM rather than directly by the operating system.

Unlike platform threads, virtual threads do not have a permanent 1:1 relationship with Linux threads.

**Platform threads**

Each platform thread has a corresponding native thread.

**Virtual threads**

Many virtual threads share fewer native execution threads.

This is commonly described as an **M:N threading model** — many virtual threads mapped onto a smaller number of platform threads.

## **3. What is a carrier thread?**

A virtual thread still needs a real operating system thread to execute instructions on the CPU.

A platform thread that executes a virtual thread is called a **carrier thread**.

There are two important terms:

|Term|Meaning|
|---|---|
|Mounting|A virtual thread begins executing on a carrier thread|
|Unmounting|A virtual thread releases its carrier thread, allowing another virtual thread to use it|

The interesting part is what happens when a virtual thread encounters a blocking operation.

## **4. What happens when a virtual thread blocks?**

Consider three virtual threads and one carrier thread.

**Virtual thread simulation**

Step 1/7
Virtual threads managed by JVM

Virtual Thread A

Executing

Virtual Thread B

Runnable

Virtual Thread C

Runnable

Carrier — native platform thread

**Virtual Thread A**

Virtual Thread A mounts onto the carrier and starts executing.
PreviousNext step

Notice what happened.

The virtual thread remains blocked from the application's perspective, but its carrier thread can execute another virtual thread.

**Blocking a virtual thread does not necessarily block its underlying platform thread.**

This is the most important concept in today's lesson.

## **5. Practical — Create your first virtual thread**

First, check your Java version:

```
java -version
```

You need Java 21 or later for the following examples.

Create `VirtualExample.java`:

```
public class VirtualExample {

    public static void main(String[] args)
            throws InterruptedException {

        Thread thread = Thread.startVirtualThread(() -> {

            System.out.println(
                Thread.currentThread()
            );

            System.out.println(
                "Is virtual: " +
                Thread.currentThread().isVirtual()
            );
        });

        thread.join();
    }
}
```

Compile and run:

```
javac VirtualExample.java
java VirtualExample
```

Possible output:

```
VirtualThread[#21]/runnable@ForkJoinPool-1-worker-1
Is virtual: true
```

Notice the `ForkJoinPool-1-worker-1` part. In this illustrative output, it identifies the carrier executing the virtual thread.

A virtual thread may resume on a different carrier after being unmounted.

## **6. Practical — Platform threads vs virtual threads**

Let's compare 100 independent tasks, each waiting for one second.

Create `ThreadComparison.java`:

```
import java.util.concurrent.*;

public class ThreadComparison {

    static void runTasks(ExecutorService executor) {

        long start = System.currentTimeMillis();

        try (executor) {
            for (int i = 0; i < 100; i++) {
                executor.submit(() -> {
                    Thread.sleep(1000);
                    return null;
                });
            }
        }

        System.out.println(
            "Duration: " +
            (System.currentTimeMillis() - start) +
            " ms"
        );
    }

    public static void main(String[] args) {

        System.out.println("Platform threads:");

        runTasks(
            Executors.newFixedThreadPool(10)
        );

        System.out.println("Virtual threads:");

        runTasks(
            Executors.newVirtualThreadPerTaskExecutor()
        );
    }
}
```

Run:

```
javac ThreadComparison.java
java ThreadComparison
```

Expected approximate output:

```
Platform threads:
Duration: 10015 ms

Virtual threads:
Duration: 1020 ms
```

Why such a difference?

**100 tasks, each waiting for one second**

Illustrative completion times

Fixed pool — 10 platform threads

1

2

3

4

5

6

7

8

9

10

10 batches of 10 tasks

# **~10 seconds**

100 virtual threads

100 overlapping waiting tasks

# **~1 second**

The virtual thread executor creates a virtual thread for each task. When those threads sleep, they can release their carriers.

The fixed platform thread pool, however, can only accommodate ten tasks at a time.

This experiment demonstrates waiting-task scalability, not a tenfold improvement in CPU processing speed. A sufficiently large platform thread pool could also overlap these 100 waiting tasks, but would require more native threads.

## **7. Can we observe virtual threads using Linux?**

Yes, but there is an interesting difference.

Create `ObserveThreads.java`:

```
import java.util.concurrent.*;

public class ObserveThreads {

    public static void main(String[] args) {

        System.out.println(
            "PID: " + ProcessHandle.current().pid()
        );

        try (var executor =
                 Executors.newVirtualThreadPerTaskExecutor()) {

            for (int i = 0; i < 10000; i++) {

                executor.submit(() -> {
                    Thread.sleep(60000);
                    return null;
                });
            }
        }
    }
}
```

Run:

```
javac ObserveThreads.java
java ObserveThreads
```

In another terminal, use the printed PID:

```
grep Threads /proc/<PID>/status
```

Replace `<PID>` with the actual number.

You will likely see far fewer than 10,000 native threads.

Why? Because Linux schedules the carrier threads, while the JVM manages the virtual threads.

|Managed by Linux|Managed by JVM|
|---|---|
|Native platform threads|Virtual threads|
|Native thread scheduling|Virtual thread scheduling|
|Native thread execution state|Virtual thread continuations|

The precise native thread count depends on your JVM version and configuration.

Press `Ctrl+C` in the original terminal when finished.

## **8. Are virtual threads faster for CPU-bound tasks?**

**No, not inherently.**

Remember your machine has six physical cores and twelve logical CPUs.

Creating 10,000 virtual threads does not create 10,000 CPUs.

**Virtual threads and workload types**

I/O-boundCPU-bound
1,000 virtual threads · 12 logical CPUs
CPU 0
CPU 1
CPU 2
CPU 3
CPU 4
CPU 5
CPU 6
CPU 7
CPU 8
CPU 9
CPU 10
CPU 11

**Most virtual threads are waiting**

Waiting virtual threads can release their carriers. Relatively few native threads can support many ongoing operations.

Conceptual illustration, not measured CPU utilization.

|Workload|Virtual thread benefit|
|---|---|
|Database queries|High potential|
|External API requests|High potential|
|Blocking network operations|High potential|
|Mathematical calculations|Limited|
|Image processing|Limited|
|Heavy encryption|Limited|

Virtual threads primarily improve **throughput and scalability for waiting workloads**, not the execution speed of individual computations.

## **9. Should we pool virtual threads?**

Generally, no.

Platform threads are pooled because creating and maintaining them is relatively expensive.

Virtual threads are designed to be lightweight and created per task.

```
Executors.newVirtualThreadPerTaskExecutor();
```

But what if we have 10,000 virtual threads and only 20 database connections?

We still need to limit access to those connections.

Remember semaphores?

```
Semaphore semaphore = new Semaphore(20);
```

A semaphore or database connection pool can control resource access independently of the number of virtual threads.

Virtual threads do not remove external resource limitations.

## **10. Virtual threads vs Node.js event loop**

This is where everything we have learned comes together.

**Node.js**

Suspends asynchronous functions while operations are pending.

**Java virtual threads**

Suspends virtual threads and reuses carriers during supported blocking operations.

|Property|Node.js|Java virtual threads|
|---|---|---|
|Scheduling unit|Callbacks and asynchronous continuations|Virtual threads|
|Scheduling mechanism|Event loop|JVM scheduler|
|Programming style|Async/await|Ordinary blocking-style code|
|Native thread usage|Relatively few for many pending I/O operations|Relatively few for many waiting virtual threads|
|Parallel application execution|Requires additional JS workers or processes|Supported across multiple carriers|
|Shared mutable objects|Within the same isolate|Across Java threads|
|Race conditions|Possible|Possible|

Both approaches try to avoid unnecessarily occupying native threads while waiting for I/O.

They achieve this using different programming and execution models.

## **11. Important limitations**

Virtual threads are not magic. There are still several things to remember.

- They do not eliminate race conditions, locks or deadlocks.
    
- They do not increase CPU capacity.
    
- Some blocking operations can still occupy or pin a carrier thread.
    
- They do not remove database connection limits or external service limits.
    

Regarding pinning, Java 21–23 can pin virtual threads during certain blocking operations inside `synchronized` sections. Java 24 substantially improved this behaviour through JEP 491. Some native-code situations can still cause pinning.

I have intentionally skipped continuation internals, scheduler implementation and advanced pinning diagnostics. Understanding mounting, unmounting and carrier threads is sufficient for our current objective.

## **Quick understanding check**

**Assessment**

0/5 correct

**1****.** **Do 10,000 virtual threads require 10,000 Linux threads?**

Yes
No

**2****.** **What executes a virtual thread on the CPU?**

A carrier thread
A separate JVM process
A database connection

**3****.** **Can a virtual thread release its carrier while waiting for supported I/O?**

Yes
No

**4****.** **Do virtual threads eliminate race conditions?**

Yes
No

**5****.** **Which workload benefits most from virtual threads?**

Heavy mathematical computation
Large numbers of waiting I/O operations

## **What you should remember**

|Concept|Meaning|
|---|---|
|Platform thread|Java thread backed by a native thread|
|Virtual thread|Lightweight thread managed by JVM|
|Carrier thread|Platform thread executing a virtual thread|
|Mounting|Virtual thread begins using a carrier|
|Unmounting|Virtual thread releases its carrier|
|Pinning|Virtual thread cannot unmount in certain circumstances|

**Virtual threads make waiting cheaper, not computation faster.**

## **Our progress**

Phases 1–5 completed · Final phase in progressPhase 6 — Java and Node.js mapping · 6/7 completed

Node.js process architecture

Node.js event loop and libuv

Node.js worker threads, child processes and cluster

Java JVM architecture and platform threads

Java executors and CompletableFuture

Java virtual threads

Java vs Node.js — final comparison

**Next lesson — Java vs Node.js: Final comparison.**

This will be our last lesson. We will consolidate all 25 lessons into a single mental model, compare how Java and Node.js utilize processes and threads, and understand which execution model is appropriate for different workloads.

No more new fundamental theory. Just connecting everything we already know.

# **Lesson 26 — Java vs Node.js: Putting everything together**

Phase 6 — Java and Node.js mapping · Final lesson

We started with a simple Linux command, `sleep 300`, to understand what a process is. We have now reached the point where we can explain how two modern programming runtimes manage thousands of concurrent operations.

Today, there is no new fundamental theory. We are connecting everything we have learned.

## **1. Both are ultimately Linux processes**

When you execute:

```
node app.js
```

Or:

```
java -jar app.jar
```

Linux creates a process in either case.

Both processes have a PID, virtual address space, native threads, open file descriptors and other operating system resources.

What differs is how each runtime organizes and executes application code.

Simplified runtime architectures. Optional Node.js workers and Java virtual threads are omitted here.

Linux does not fundamentally care whether your application is written in Java, JavaScript, Python, Go or C. It manages the native execution resources requested by those runtimes.

## **2. Three execution models you now understand**

### **Model A — Node.js event-driven execution**

One main JavaScript thread manages many ongoing asynchronous operations. When an operation is pending, the thread can execute other JavaScript.

### **Model B — Java platform threads**

Multiple native-backed Java threads execute application code. When one thread blocks, other runnable threads can continue.

### **Model C — Java virtual threads**

Many lightweight Java threads are scheduled onto fewer native carrier threads. During supported blocking operations, virtual threads can release their carriers.

Three different ways of mapping application work onto native execution threads. Thread counts are illustrative.

All three models support concurrency. However, they achieve it differently.

## **3. How would they handle 1,000 requests?**

Imagine 1,000 independent requests, each requiring a database operation that takes one second.

Assume the database has sufficient capacity and the application performs negligible computation.

**Execution model comparison**

Node.js asynchronous I/O
Java platform thread pool
Java virtual threads
Incoming requests

**1,000**

Concurrent operations

# **1,000**

Estimated completion time

# **1****s**

Request distribution
■ In progress: 1000■ Queued: 0

One main JavaScript thread can coordinate many pending asynchronous network operations.

Idealized teaching model, not a benchmark. Real performance depends on CPU work, database connections, network capacity and runtime overhead.

Notice that Node.js and Java virtual threads solve a similar problem: avoiding the unnecessary occupation of native threads while waiting.

Neither approach makes the database itself faster.

## **4. What about CPU-intensive operations?**

This is where the comparison changes.

Suppose your application needs to perform heavy calculations.

|Execution model|Behaviour|
|---|---|
|Node.js main thread|Calculation occupies the main JavaScript thread|
|Node.js worker threads|Calculations can execute in parallel|
|Node.js cluster|Multiple processes can execute calculations independently|
|Java platform threads|Calculations can execute in parallel|
|Java virtual threads|Calculations can execute across carriers, but remain limited by CPU capacity|

Remember your machine's configuration:

Physical CPUs

# **1**

Physical cores

# **6**

Logical CPUs

# **12**

Regardless of whether you create 100 Java threads, 10,000 virtual threads or 50 Node.js workers, you still have the same underlying CPU resources.

**Concurrency is not unlimited computational capacity.**

## **5. Complete Java vs Node.js comparison**

|Concept|Node.js|Java|
|---|---|---|
|Running application|Node.js process|JVM process|
|Default application execution|Main JavaScript thread|Main thread; additional threads as required|
|Native runtime threads|V8 and libuv workers|GC, JIT and JVM workers|
|Application multithreading|`worker_threads`|Platform and virtual threads|
|Application memory sharing|Separate JS heaps between workers|Shared Java heap|
|Asynchronous result|Promise|CompletableFuture|
|Waiting for a result|`await` suspends the async function|`get()` and `join()` can block the calling thread|
|Background task execution|libuv or explicit workers|Executors|
|Native thread reuse|libuv thread pool|Platform thread pools|
|Lightweight I/O concurrency|Event loop|Virtual threads or non-blocking I/O|
|Multiple processes|Cluster, child processes|Multiple JVMs, ProcessBuilder|
|Shared-memory synchronization|`Atomics`, explicit shared memory|Locks, synchronized, atomics|
|Race conditions|Possible|Possible|
|Deadlocks|Possible|Possible|
|IPC|Pipes, sockets, messages|Pipes, sockets, messages|

You should now understand the reasoning behind every row in this table, rather than simply memorizing it.

## **6. Mapping your knowledge to real problems**

This is where the return on investment from our entire course becomes apparent.

|Problem you encounter|Concepts to apply|
|---|---|
|Node.js API freezes during computation|Main thread, CPU-bound work, event loop blocking|
|Java application has thousands of native threads|Platform threads, thread pools, virtual threads|
|CPU usage is low but requests are slow|Blocking, I/O, resource contention|
|CPU usage is high but throughput is poor|CPU saturation, context switching, contention|
|Shared counter produces incorrect results|Race conditions, atomicity|
|Two threads are permanently stuck|Deadlocks, lock ordering|
|Application runs out of database connections|Semaphores, resource pools|
|Multiple application instances have inconsistent caches|Process memory isolation, IPC|
|Background tasks are taking too long|Thread pool saturation, task queues|
|Increasing libuv pool size doesn't speed up JS|Difference between native workers and JS workers|

You don't necessarily need to remember every Linux command or Java API. You need to recognize which concept explains the problem.

## **7. Your Linux debugging cheat sheet**

These are the commands from our course that are worth retaining.

|Command|Purpose|
|---|---|
|`ps -ef`|List processes|
|`pstree -p`|View process hierarchy|
|`ps -T -p PID`|List threads of a process|
|`top`|Monitor CPU and memory|
|`top -H -p PID`|Monitor individual threads|
|`grep Threads /proc/PID/status`|Count native threads|
|`nproc`|Check available processing units|
|`lscpu`|Inspect CPU configuration|
|`time command`|Compare elapsed and CPU time|
|`ss -tlnp`|Inspect listening TCP sockets|
|`strace`|Observe system calls|
|`jps -l`|Identify Java processes|
|`jstack PID`|Inspect Java thread stacks and detect certain deadlocks|
|`kill -TERM PID`|Request process termination|

Replace `PID` with the actual process identifier when executing these commands.

You can look up their additional options whenever you need them.

# **Final assessment**

Let's see how much of the entire course you have understood.

Final assessment score

# **0** **/ 15**

Answered

## **0****/15**

**1. What is the fundamental difference between a process and a thread?**

Processes execute code but threads cannot
Processes normally have separate address spaces; threads share their process address space
Threads always have separate memory

**2. Can 1,000 software threads exist on a machine with 12 logical CPUs?**

Yes
No

**3. Does a sleeping thread continuously consume CPU?**

Yes
No

**4. Can concurrency exist without parallelism?**

Yes
No

**5. Does Promise.all() create JavaScript threads?**

Yes
No

**6. What is the main purpose of a thread pool?**

Increase physical CPU cores
Reuse workers and manage task execution
Provide separate process memory

**7. Why can count++ cause a race condition?**

It is always atomic
It involves a read-modify-write sequence
It creates another process

**8. Which mechanism allows up to five concurrent accesses to a resource?**

Mutex
Semaphore with five permits
Process ID

**9. Can deadlocked threads consume almost no CPU?**

Yes
No

**10. Do Node.js cluster workers share ordinary JavaScript variables?**

Yes
No

**11. Does every asynchronous Node.js operation use the libuv thread pool?**

Yes
No

**12. Do Java platform threads normally share Java objects?**

Yes
No

**13. Do 10,000 Java virtual threads require 10,000 Linux threads?**

Yes
No

**14. Does increasing thread count automatically improve CPU-bound performance?**

Yes
No

**15. Can separate processes experience race conditions when updating the same database record?**

Yes
No

Reset assessment

# **Course completed**

# **Processes and Threads**

Linux fundamentals, Java and Node.js
Phases covered

# **6/6**

Lessons covered

# **26/26**

Curriculum

# **100%**

Process fundamentals
Thread fundamentals
CPU and execution concepts
Thread behaviour and execution
Thread coordination and communication
Java and Node.js mapping

## **The final mental model**

If you forget everything else, remember these principles.

1. **A process provides resources and isolation.**
    
2. **A thread executes instructions.**
    
3. **The operating system schedules native threads onto CPUs.**
    
4. **Waiting and computation are different activities.**
    
5. **Concurrency and parallelism are different concepts.**
    
6. **Shared mutable resources require coordination.**
    
7. **Programming runtimes provide different abstractions over the same underlying operating system resources.**
    

## **What should you learn next?**

As a Java and Node.js backend developer, these would be valuable complementary subjects.

|Subject|Priority|
|---|---|
|Networking — TCP, sockets, HTTP|Very high|
|Database transactions and isolation levels|Very high|
|Database connection pooling|High|
|Memory management and garbage collection|High|
|Linux file descriptors|High|
|Application performance profiling|High|
|Distributed systems fundamentals|High|
|Advanced kernel internals|Optional|

But these are separate learning journeys. We don't need to extend our processes and threads course into another rabbit hole.

We have intentionally excluded advanced kernel scheduling algorithms, CPU cache coherence, assembly instructions, detailed Java memory model semantics and runtime implementation internals. You can study those later when a specific engineering problem demands them.

**My recommendation is to stop adding theory here and consolidate what you have learned through the practical experiments.**

You have now covered the foundational knowledge of processes and threads that a backend developer should understand. Mastery will come from applying these concepts while developing, debugging and observing real applications.


I would approach interview preparation exactly as we approached processes and threads: **learn the fundamentals, understand why things work, practise them, and finally connect them to Java and Node.js.**

However, we should make the remaining learning journeys more compact. You don't need 26 lessons for every subject.

As an existing backend developer, your goal should be to strengthen your engineering fundamentals rather than relearn programming.

# **Backend developer interview roadmap**

01

**Operating systems and concurrency**

3–4 weeks · Already studying

Processes, threads, scheduling, locks, asynchronous execution

02

**Databases and SQL**

3–4 weeks · Next priority

Queries, joins, indexes, transactions, isolation, locking

03

**Networking and HTTP**

1–2 weeks

TCP, UDP, DNS, HTTP, HTTPS, sockets, WebSockets

04

**Programming language internals**

2–3 weeks

Java, JVM, Node.js, memory management, garbage collection

05

**Backend engineering**

2 weeks

Authentication, authorization, caching, queues, API design, idempotency

06

**System design**

3–4 weeks

Scaling, load balancing, replication, partitioning, distributed systems

07

**Data structures and algorithms**

Ongoing — 30 min/day

Arrays, maps, trees, graphs, searching, sorting, complexity

# **1. How I would teach you databases and SQL**

I would use PostgreSQL for practical learning because it allows us to explore both SQL and database internals.

The goal is not simply to learn how to write queries. You should understand what happens inside the database when you execute them.

|Phase|Topics|
|---|---|
|1. Fundamentals|Tables, rows, schemas, primary keys, foreign keys, constraints|
|2. SQL queries|Joins, grouping, subqueries, CTEs, window functions|
|3. Database design|Relationships, normalization, denormalization|
|4. Indexes|B-tree, composite indexes, unique indexes, index selection|
|5. Query execution|Full table scans, index scans, `EXPLAIN ANALYZE`, query optimization|
|6. Transactions|ACID, commit, rollback, atomicity|
|7. Concurrency|Isolation levels, MVCC, database locks, deadlocks|
|8. Application integration|Connection pools, N+1 problem, ORM behaviour, pagination|
|9. Scaling|Replication, partitioning, sharding, read replicas|

Notice that database concurrency will become significantly easier because you have already studied processes, threads, race conditions and locks.

By the end, you should be able to answer questions such as:

- Why is my query slow even though I have an index?
    
- What happens when two transactions update the same row?
    
- Why do database deadlocks occur?
    
- How does a composite index work?
    
- Why do we need database connection pools?
    
- What happens internally when I execute a SQL query?
    

These are high-value backend interview questions.

# **2. What depth should you target?**

Not every subject deserves equal attention.

|Subject|Target understanding|Priority|
|---|---|---|
|SQL and databases|Strong|Very high|
|Java and Node.js|Strong|Very high|
|Data structures and algorithms|Strong fundamentals|Very high|
|Operating systems|Practical understanding|High|
|Networking|Practical understanding|High|
|System design|Strong fundamentals|High|
|Redis and caching|Practical understanding|High|
|Message queues|Practical understanding|High|
|Docker|Working knowledge|Medium|
|Kubernetes|Basic understanding|Medium|
|Advanced Linux internals|Awareness|Low|
|CPU architecture and assembly|Awareness|Low|

The priorities are aimed at general mid-level backend interviews. Individual companies may emphasize different areas.

# **3. A realistic three-month preparation plan**

Assuming you can dedicate around 1.5–2 hours daily.

Month

# **1**

**Strengthen fundamentals**  
Processes and threads, SQL, database design, indexes and transactions

Month

# **2**

**Become stronger at backend engineering**  
Networking, Java and Node.js internals, Redis, message queues, API design and security

Month

# **3**

**Become interview-ready**  
System design, revision, coding problems, mock interviews and explaining previous projects

Practise data structures and algorithms throughout all three months, rather than leaving them until the end.

## **4. Daily learning routine**

### **Two-hour daily routine**

30m

45m

30m

15m

Learn one fundamental concept
30 min
Practical implementation
45 min
DSA problem solving
30 min
Revision and interview questions
15 min

## **5. When should you consider a topic completed?**

For every concept, ask yourself four questions:

- Can I explain **what** it is?
    
- Can I explain **why** it exists?
    
- Can I demonstrate it practically?
    
- Can I explain **when to use it and when not to use it?**
    

If you can answer all four without relying heavily on notes, you have a useful level of understanding.

**My recommendation for your learning order:**

Processes and Threads → Databases and SQL → Networking → Java and Node.js Internals → Backend Engineering → System Design.

Keep DSA running in parallel.

With your existing development experience, three to four months of consistent preparation could make a substantial difference to your interview readiness. It won't guarantee passing every interview, but it will give you a much stronger foundation.

And for our future learning sessions, we should follow one rule: **maximum practical value with minimum unnecessary theoretical depth.**