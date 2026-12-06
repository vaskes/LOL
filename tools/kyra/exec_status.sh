#!/bin/bash
# The status of the executor of the port: is he there, is he working, what
# did he do last.  The operator runs it to see the state of the machine
# without waiting for the agent.
#
#   exec_status.sh            the status once
#   exec_status.sh --watch    the status every minute into exec_status.log
set -u

DB=/opt/hermes/data/state.db
TREE=/opt/hermes/sandbox/docker/default/workspace/lol
LOG=/opt/lol/exec_status.log

session_line() {
	python3 - "$DB" <<'PY' 2>/dev/null
import sqlite3, sys, time
try:
	c = sqlite3.connect('file:%s?mode=ro' % sys.argv[1], uri=True)
	r = list(c.execute('select id, last_activity_at, last_activity_description,'
	                   ' message_count from sessions order by last_activity_at desc limit 1'))[0]
	age = int(time.time()) - int(r[1])
	print('%s|%d|%s|%d' % (r[0][:26], age, (r[1 + 1] or '').replace('|', '/'), r[3]))
except Exception as e:
	print('ERR|%s|0' % e)
PY
}

status() {
	local PID fifo sess age desc msgs head_commit runs load
	PID=$(pgrep -f 'runtime/pty_new1[0-9][.]py' | tail -1)
	if [ -z "$PID" ]; then
		echo "$(date +%H:%M:%S)  the executor: NO CLIENT (the session of the port is down)"
		return
	fi
	fifo=$(ls -l "/proc/$PID/fd/3" 2>/dev/null | sed 's/.*-> //')
	sess=$(session_line)
	age=$(printf '%s' "$sess" | cut -d'|' -f2)
	desc=$(printf '%s' "$sess" | cut -d'|' -f3)
	msgs=$(printf '%s' "$sess" | cut -d'|' -f4)
	head_commit=$(git -C "$TREE" log --oneline -1 2>/dev/null | cut -c1-60)
	runs=$(pgrep -fc "lolcore --path" 2>/dev/null | head -1)
	load=$(cut -d' ' -f1 /proc/loadavg)
	printf '%s  the client %s  the FIFO %s  the session %s  the silence %ss  "%s"  the messages %s  the runs %s  the load %s\n' \
		"$(date +%H:%M:%S)" "$PID" "${fifo:-none}" \
		"$(printf '%s' "$sess" | cut -d'|' -f1)" "$age" "$desc" "$msgs" "$runs" "$load"
	[ -n "$head_commit" ] && printf '        the last commit of the executor: %s\n' "$head_commit"
}

if [ "${1:-}" = "--watch" ]; then
	echo "the status every minute into $LOG (ctrl-c to stop)"
	while true; do
		status >>"$LOG" 2>&1
		sleep 60
	done
else
	status
fi
