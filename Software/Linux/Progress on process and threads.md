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