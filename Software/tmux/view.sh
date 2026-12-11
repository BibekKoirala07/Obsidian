#!/bin/bash
f="$1"
printf '\033[?25l'
while true; do
  clear
  tr -d '\000-\010\013-\037\177' < "$f"
  sleep 5
done
