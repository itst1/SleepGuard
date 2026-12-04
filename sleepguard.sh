#!/bin/sh
# 管理者権限で実行される補助スクリプト
#   start 秒数 : スリープ無効化し、秒数後に自動で戻す (0 = 無期限)
#   stop       : スリープを元に戻す
#   timer 秒数 : (内部用) 秒数待ってから元に戻す
kill_timers() {
  pkill -f 'sleepguard.sh timer' 2>/dev/null
  pkill -f 'sleep [0-9]+; pmset -a disablesleep 0' 2>/dev/null
}
case "$1" in
  start)
    kill_timers
    pmset -a disablesleep 1
    if [ "${2:-0}" -gt 0 ]; then
      nohup /bin/sh "$0" timer "$2" >/dev/null 2>&1 &
    fi
    ;;
  stop)
    kill_timers
    pmset -a disablesleep 0
    ;;
  timer)
    sleep "$2"
    pmset -a disablesleep 0
    ;;
esac
