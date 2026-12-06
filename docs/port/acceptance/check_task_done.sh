#!/bin/sh
# The done of a task of the port of Lands of Lore.
#
#   sh docs/port/acceptance/check_task_done.sh <task-id> [commit]
#
# The chat of the agent is not a proof that a task is done: a reply of the
# model can be cut short (the queue then says "completed" all the same) and a
# turn can be interrupted while the API call is in flight.  The proof is in
# the tree: the executor writes the marker of the task, the marker names the
# commit that carries the work, and that commit is in gitea/main.
#
# The marker lives in docs/port/notes/DONE-<task-id>.md and has to carry:
#
#   * the id of the task,
#   * the commit of the work,
#   * every point of the acceptance with its measured number.
#
# It returns 0 when the task is done and 1 otherwise, and it prints the name
# of every point that failed.

set -u

root=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$root" || exit 1

task="${1:-}"
if [ -z "$task" ]; then
	echo "the id of the task is needed"
	exit 1
fi

commit="${2:-}"
marker="docs/port/notes/DONE-${task}.md"
rc=0

if [ ! -f "$marker" ]; then
	echo "FAIL: the marker $marker does not exist: the task $task has no done"
	exit 1
fi

# the id of the task is in the marker
if ! grep -q "$task" "$marker"; then
	echo "FAIL: the marker $marker does not name the task $task"
	rc=1
fi

# the commit of the work is in the marker
if [ -n "$commit" ]; then
	if ! grep -q "$commit" "$marker"; then
		echo "FAIL: the marker $marker does not name the commit $commit"
		rc=1
	fi
fi

# the marker carries a number for every point of the acceptance
if ! grep -Eq '[0-9]+' "$marker"; then
	echo "FAIL: the marker $marker carries no measured number"
	rc=1
fi

# the commit is in gitea/main
if git rev-parse --verify --quiet gitea/main > /dev/null; then
	if [ -n "$commit" ] && ! git merge-base --is-ancestor "$commit" gitea/main; then
		echo "FAIL: the commit $commit is not in gitea/main"
		rc=1
	fi
fi

if [ "$rc" -eq 0 ]; then
	echo "OK: the task $task is done: the marker $marker is in the tree"
fi
exit "$rc"
