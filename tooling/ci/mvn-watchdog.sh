#!/usr/bin/env bash
# Maven with a time limit, so a build that hangs leaves evidence instead of a cancelled job with no output (the
# example scripts keep Maven's output in a file, which a cancelled job never prints). CI passes it as MVN.
# Usage: REAL_MVN=<mvn> mvn-watchdog.sh <maven arguments>. MVN_TIMEOUT: seconds for one Maven run (default 900).
# MVN_DEADLINE: epoch seconds by which every run ends; CI sets it before the job's own limit, because a cancelled job
# reports nothing (the runner signals the step's shell only, then kills the rest). Maven's output (stderr merged into
# stdout) comes out when Maven ends, with Maven's exit code. Past either limit: SIGQUIT to every Java process of the
# run (each prints its thread dump into that output), then the processes and the output (download lines left out) go to
# file descriptor 3 when the caller opened it (`exec 3>&1`), else to stderr, the run is killed and exit is 124.
# MVN_DUMP_WAIT: seconds to wait for the dumps (default 15).
set -uo pipefail
mvn="${REAL_MVN:?REAL_MVN is not set}"
limit="${MVN_TIMEOUT:-900}"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

descendants() {
  local child
  for child in $(pgrep -P "$1"); do echo "$child"; descendants "$child"; done
}

processes_of() {
  local p
  for p in "$@"; do ps -o pid=,ppid=,etime=,args= -p "$p"; done
}

# stop <why>: kills the run, reports and exits 124. $run and $processes are set by the caller.
stop() {
  local report=2 token="mvn-watchdog-$$-$RANDOM$RANDOM"
  # shellcheck disable=SC2086 # one word per process
  kill -KILL $run 2>/dev/null
  wait "$pid" 2>/dev/null
  { true >&3; } 2>/dev/null && report=3
  {
    echo "::error::Maven $1 and was killed (mvn $arguments, in $PWD)"
    echo "::group::Processes and Maven output"
    # Maven's output is not to be read as workflow commands.
    echo "::stop-commands::$token"
    echo "$processes"
    grep -vE 'Download(ing|ed) from ' "$out"
    echo "::$token::"
    echo "::endgroup::"
  } >&"$report"
  echo "[ERROR] Maven $1 and was killed by mvn-watchdog.sh"
  exit 124
}

arguments="$*"
"$mvn" "$@" > "$out" 2>&1 3>&- &
pid=$!
# A background process ignores Ctrl-C: end the run with the watchdog, and keep what Maven printed.
trap 'kill -KILL "$pid" $(descendants "$pid") 2>/dev/null; cat "$out"; exit 130' INT TERM

start=$SECONDS
while kill -0 "$pid" 2>/dev/null; do
  why=""
  [ $((SECONDS - start)) -ge "$limit" ] && why="did not end in ${limit} s"
  [ -n "${MVN_DEADLINE:-}" ] && [ "$(date +%s)" -ge "$MVN_DEADLINE" ] && why="was still running at MVN_DEADLINE"
  if [ -n "$why" ]; then
    run="$pid $(descendants "$pid" | tr '\n' ' ')"
    # shellcheck disable=SC2086 # one word per process
    processes="$(processes_of $run)"
    for p in $run; do
      case "$(ps -o comm= -p "$p")" in *java) kill -QUIT "$p" ;; esac
    done
    sleep "${MVN_DUMP_WAIT:-15}"
    stop "$why"
  fi
  sleep 1
done
wait "$pid"; rc=$?
cat "$out"
exit "$rc"
