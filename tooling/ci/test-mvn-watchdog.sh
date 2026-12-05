#!/usr/bin/env bash
# Tests mvn-watchdog.sh with a stand-in for Maven: a run in time keeps its output and exit code; a run past the limit
# ends with 124, reports on fd 3 (stderr without it) and leaves no process behind; a Java process behind a shell, as
# MUnit's runtime is, prints its thread dump; MVN_DEADLINE ends a run before MVN_TIMEOUT; a TERM keeps the output. Needs Java 11+ (JAVA_HOME or the PATH).
# Usage: test-mvn-watchdog.sh. Exit 0 = passes.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "${tmp:?}"' EXIT
fail() { echo "FAILED: $1"; exit 1; }

cat > "$tmp/Hang.java" <<'EOF2'
public class Hang {
  public static void main(String[] args) throws Exception { System.out.println("java is up"); Thread.sleep(60000); }
}
EOF2
cat > "$tmp/mvn" <<'EOF2'
#!/usr/bin/env bash
echo "args: $*"
if [ "$1" = hang ]; then
  echo "[INFO] Downloading from somewhere: noise"
  echo "[INFO] last line before the hang"
  sleep 60 &
  echo $! > "$CHILD_PID"
  wait
fi
if [ "$1" = hang-java ]; then
  sh -c '"${JAVA_HOME:+$JAVA_HOME/bin/}java" "$0"; true' "$(dirname "$0")/Hang.java"
fi
exit "$2"
EOF2
chmod +x "$tmp/mvn"
export REAL_MVN="$tmp/mvn" CHILD_PID="$tmp/child" MVN_DUMP_WAIT=3
dog="$here/mvn-watchdog.sh"

out="$(MVN_TIMEOUT=30 bash "$dog" ok 7)"; rc=$?
[ "$rc" = 7 ] || fail "exit code of a run in time: $rc, wanted 7"
[ "$out" = "args: ok 7" ] || fail "output of a run in time: $out"

MVN_TIMEOUT=2 bash "$dog" hang 0 > "$tmp/out" 3> "$tmp/report"; rc=$?
[ "$rc" = 124 ] || fail "exit code of a hung run: $rc, wanted 124"
grep -q '^::error::' "$tmp/report" || fail "no error line on fd 3"
grep -q 'last line before the hang' "$tmp/report" || fail "Maven output not on fd 3"
grep -q 'sleep 60' "$tmp/report" || fail "processes not on fd 3"
! grep -q 'noise' "$tmp/report" || fail "download lines not left out"
grep -q '^\[ERROR\]' "$tmp/out" || fail "no error line in the output"
sleep 1
! kill -0 "$(cat "$tmp/child")" 2>/dev/null || fail "a process of the hung run is still alive"

MVN_TIMEOUT=2 bash "$dog" hang 0 > /dev/null 2> "$tmp/err" 3>&-; rc=$?
[ "$rc" = 124 ] || fail "exit code without fd 3: $rc, wanted 124"
grep -q 'last line before the hang' "$tmp/err" || fail "report not on stderr without fd 3"

MVN_TIMEOUT=15 bash "$dog" hang-java 0 > /dev/null 3> "$tmp/report"; rc=$?
[ "$rc" = 124 ] || fail "exit code of a hung Java run: $rc, wanted 124"
grep -q 'java is up' "$tmp/report" || fail "the Java stand-in did not start"
grep -q 'Full thread dump' "$tmp/report" || fail "no thread dump of the Java process"

MVN_TIMEOUT=60 MVN_DEADLINE=$(($(date +%s) + 2)) bash "$dog" hang 0 > /dev/null 3> "$tmp/report"; rc=$?
[ "$rc" = 124 ] || fail "exit code at the deadline: $rc, wanted 124"
grep -q 'MVN_DEADLINE' "$tmp/report" || fail "the deadline is not named in the report"

rm -f "$tmp/child"
MVN_TIMEOUT=60 bash "$dog" hang 0 > "$tmp/out" &
watchdog=$!
for _ in $(seq 1 20); do [ -s "$tmp/child" ] && break; sleep 0.5; done
kill -TERM "$watchdog"; wait "$watchdog"; rc=$?
[ "$rc" = 130 ] || fail "exit code after TERM: $rc, wanted 130"
grep -q 'last line before the hang' "$tmp/out" || fail "Maven output lost on TERM"
sleep 1
! kill -0 "$(cat "$tmp/child")" 2>/dev/null || fail "a process of the interrupted run is still alive"

echo "mvn-watchdog.sh: OK"
