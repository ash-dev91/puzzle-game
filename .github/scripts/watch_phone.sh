#!/usr/bin/env bash
# Notes every five seconds how much of the computer the virtual phone uses, and
# every 30 seconds how much memory the game uses. A virtual phone that stops
# can't be asked afterwards.
set -u
app=com.braincrown.brain_crown
echo "time  free_MB  phone_MB  phone_threads  phone_files  load  game_KB"
for ((i = 0; ; i++)); do
  phone=$(pgrep -f qemu-system | head -1)
  game=
  if [ $((i % 6)) = 0 ] && [ -n "$phone" ]; then
    game=$(timeout 10 adb shell dumpsys meminfo "$app" 2> /dev/null \
      | awk '/TOTAL PSS|Graphics:|GL mtrack|EGL mtrack|Native Heap:/ { printf "%s ", $0 }' | tr -s ' ')
  fi
  echo "$(date +%T)  $(awk '/MemAvailable/ { print int($2 / 1024) }' /proc/meminfo)" \
    "$(awk '/VmRSS/ { print int($2 / 1024) }' "/proc/${phone:-0}/status" 2> /dev/null || echo gone)" \
    "$(awk '/Threads/ { print $2 }' "/proc/${phone:-0}/status" 2> /dev/null)" \
    "$(find "/proc/${phone:-0}/fd" 2> /dev/null | wc -l)" \
    "$(cut -d' ' -f1 /proc/loadavg)  $game"
  sleep 5
done
