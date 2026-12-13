type ls
whatis ls
which ls
whereis ls
command -v ls
help cd
man bash
echo $SHELL
echo $PATH
alias
export
printenv
source
history

type / command -v what is this command
man / help / --help   docs
echo $VAR / env       variables
export VAR=x          env for child processes
$PATH                 where commands are found
alias / ~/.bashrc     shortcuts, startup files
cmd1 | cmd2           pipe
> >> < 2>&1           redirection, stderr
&& || ;               chaining, exit codes
$?                    last exit status
$(cmd) / `cmd`        command substitution
* ? [ ] { }           globbing, brace expansion
"" vs ''              quoting
if / for / while      control flow
function f() { }      functions
set -euo pipefail     safe scripts
history / Ctrl+r      recall commands