
ps aux            all processes, PID, state
pstree -p         parent/child tree
top / htop        live CPU, memory, load
pgrep -a name     find PID by name
kill -15 PID      SIGTERM, graceful stop
kill -9 PID       SIGKILL, force
jobs / bg / fg    foreground, background
nohup cmd &       survive logout
nice / renice     priority
lsof -p PID       open files of process
strace -p PID     system calls
/proc/PID/        process info as files
systemctl status  services, daemons
journalctl -u svc service logs
free -h / vmstat  memory, swap
ulimit -a         resource limits