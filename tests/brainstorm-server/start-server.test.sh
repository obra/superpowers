#!/usr/bin/env bash
# Fast tests for start-server.sh shell-only platform decisions.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
START_SCRIPT="$REPO_ROOT/skills/brainstorming/scripts/start-server.sh"

TEST_DIR="${TMPDIR:-/tmp}/brainstorm-start-test-$$"
passed=0
failed=0

# Real servers started by the integration section (nohup'd by start-server.sh,
# so not children of this shell) get killed here as a backstop.
SERVER_PIDS=()

cleanup() {
  local pid
  for pid in ${SERVER_PIDS[@]+"${SERVER_PIDS[@]}"}; do
    kill -9 "$pid" 2>/dev/null || true
  done
  rm -rf "$TEST_DIR"
}
trap cleanup EXIT

pass() {
  echo "  PASS: $1"
  passed=$((passed + 1))
}

fail() {
  echo "  FAIL: $1"
  echo "    $2"
  failed=$((failed + 1))
}

make_fake_uname() {
  local fake_bin="$1"
  cat > "$fake_bin/uname" <<'EOF'
#!/usr/bin/env bash
if [[ "${1:-}" == "-s" ]]; then
  echo "MINGW64_NT-10.0"
else
  /usr/bin/uname "$@"
fi
EOF
  chmod +x "$fake_bin/uname"
}

echo ""
echo "--- start-server.sh platform detection ---"

mkdir -p "$TEST_DIR/fake-bin" "$TEST_DIR/project"
make_fake_uname "$TEST_DIR/fake-bin"

cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "CAPTURED_OWNER_PID=${BRAINSTORM_OWNER_PID:-__UNSET__}"
printf 'CAPTURED_ARGV=%s\n' "$@"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

captured=$(
  PATH="$TEST_DIR/fake-bin:$PATH" \
    MSYSTEM="" \
    bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" --foreground 2>/dev/null || true
)
owner_pid_value=$(echo "$captured" | grep "CAPTURED_OWNER_PID=" | head -1 | sed 's/CAPTURED_OWNER_PID=//')

if [[ "$owner_pid_value" == "" || "$owner_pid_value" == "__UNSET__" ]]; then
  pass "clears BRAINSTORM_OWNER_PID when uname reports a Windows-like shell"
else
  fail "clears BRAINSTORM_OWNER_PID when uname reports a Windows-like shell" \
       "expected empty or unset, got '$owner_pid_value'"
fi

if echo "$captured" | grep -Eq '^CAPTURED_ARGV=--brainstorm-server-id=[A-Za-z0-9_-]{32,64}$'; then
  pass "passes shell-safe server instance id argv"
else
  fail "passes shell-safe server instance id argv" \
       "expected exact --brainstorm-server-id=<safe id> argv line, got: $captured"
fi

server_id_file=$(find "$TEST_DIR/project/.superpowers/brainstorm" -name server-instance-id -print 2>/dev/null | head -1)
server_id_value=""
if [[ -n "$server_id_file" ]]; then
  server_id_value="$(tr -d '\r\n' < "$server_id_file")"
fi
if [[ "$server_id_value" =~ ^[A-Za-z0-9_-]{32,64}$ ]]; then
  pass "writes shell-safe server-instance-id state file"
else
  fail "writes shell-safe server-instance-id state file" \
       "expected valid id in state, got '$server_id_value'"
fi

rm -rf "$TEST_DIR/project"/*

cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "FOREGROUND_MODE=true"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

captured=$(
  PATH="$TEST_DIR/fake-bin:$PATH" \
    MSYSTEM="" \
    bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" 2>/dev/null || true
)

if echo "$captured" | grep -q "FOREGROUND_MODE=true"; then
  pass "auto-foregrounds when uname reports a Windows-like shell"
else
  fail "auto-foregrounds when uname reports a Windows-like shell" \
       "expected foreground node path, got: $captured"
fi

echo ""
echo "--- start-server.sh relative --project-dir ---"

cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "CAPTURED_BRAINSTORM_DIR=${BRAINSTORM_DIR:-__UNSET__}"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

# The script cds into its own directory before starting the server, so a
# relative --project-dir must be resolved against the caller's cwd first.
# Covers an existing dir and a not-yet-created one, both with spaces.
for relative_dir in "." "new project dir"; do
  caller_dir="$TEST_DIR/caller with space"
  rm -rf "$caller_dir"
  mkdir -p "$caller_dir"
  expected_root="$(cd "$caller_dir" && pwd)"
  if [[ "$relative_dir" != "." ]]; then
    expected_root="$expected_root/$relative_dir"
  fi

  captured=$(
    cd "$caller_dir" &&
      PATH="$TEST_DIR/fake-bin:$PATH" \
        MSYSTEM="" \
        bash "$START_SCRIPT" --project-dir "$relative_dir" --foreground 2>&1 || true
  )
  brainstorm_dir=$(echo "$captured" | grep "CAPTURED_BRAINSTORM_DIR=" | head -1 | sed 's/CAPTURED_BRAINSTORM_DIR=//')

  case "$brainstorm_dir" in
    "$expected_root/.superpowers/brainstorm/"*)
      pass "--project-dir '$relative_dir' gives the server an absolute session dir under the caller's cwd" ;;
    *)
      fail "--project-dir '$relative_dir' gives the server an absolute session dir under the caller's cwd" \
           "expected prefix '$expected_root/.superpowers/brainstorm/', got: $captured" ;;
  esac

  if [[ -n "$brainstorm_dir" && -f "$brainstorm_dir/state/server.pid" ]]; then
    pass "--project-dir '$relative_dir' writes server.pid into the project session dir"
  else
    fail "--project-dir '$relative_dir' writes server.pid into the project session dir" \
         "no server.pid under '$brainstorm_dir/state', output: $captured"
  fi
done

echo ""
echo "--- start-server.sh stable project session dir ---"

# Fresh project: earlier sections left per-invocation session dirs behind.
rm -rf "$TEST_DIR/project"
mkdir -p "$TEST_DIR/project"

cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "STUB_SERVER_STARTED"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

run_stub_server() {
  PATH="$TEST_DIR/fake-bin:$PATH" \
    MSYSTEM="" \
    bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" --foreground >/dev/null 2>&1 || true
}

brainstorm_root="$TEST_DIR/project/.superpowers/brainstorm"
state_dir="$brainstorm_root/server/state"

# First start with --project-dir: must land in the stable server/ dir.
run_stub_server

if [[ -f "$state_dir/server.pid" ]]; then
  pass "project mode uses a stable session dir (server/state/server.pid written)"
else
  fail "project mode uses a stable session dir (server/state/server.pid written)" \
       "expected $state_dir/server.pid to exist"
fi

# Simulate a previous run's shutdown marker and accumulated event history.
mkdir -p "$state_dir"
printf '{"reason":"idle timeout","timestamp":1}\n' > "$state_dir/server-stopped"
printf '{"type":"click","choice":"keepme"}\n' > "$state_dir/events"

# Restart: must reuse the same dir and clear the shutdown marker.
run_stub_server

stale_dirs=$(find "$brainstorm_root" -maxdepth 1 -type d -name '*-*' | wc -l | tr -d ' ')
if [[ "$stale_dirs" == "0" ]]; then
  pass "project mode reuses the stable session dir on restart (no <pid>-<epoch> dirs)"
else
  fail "project mode reuses the stable session dir on restart (no <pid>-<epoch> dirs)" \
       "expected 0 per-invocation dirs under $brainstorm_root, found $stale_dirs"
fi

if [[ ! -e "$state_dir/server-stopped" ]]; then
  pass "server-stopped marker is cleared on restart"
else
  fail "server-stopped marker is cleared on restart" \
       "$state_dir/server-stopped still exists after a successful restart"
fi

if grep -q "keepme" "$state_dir/events" 2>/dev/null; then
  pass "event history survives a restart in project mode"
else
  fail "event history survives a restart in project mode" \
       "expected 'keepme' to survive in $state_dir/events"
fi

echo ""
echo "--- start-server.sh tmp mode keeps per-invocation dirs ---"

# The /tmp branch hardcodes its base, so snapshot the real /tmp/brainstorm-*
# dirs around two stub runs and require exactly two new, distinct,
# <pid>-<epoch>-shaped dirs to appear.
tmp_before_file="$TEST_DIR/tmp-brainstorm-dirs.before"
tmp_after_file="$TEST_DIR/tmp-brainstorm-dirs.after"
find /tmp/ -maxdepth 1 -type d -name 'brainstorm-*' | sort > "$tmp_before_file"

run_stub_server_tmp() {
  PATH="$TEST_DIR/fake-bin:$PATH" \
    MSYSTEM="" \
    bash "$START_SCRIPT" --foreground >/dev/null 2>&1 || true
}
run_stub_server_tmp
run_stub_server_tmp

find /tmp/ -maxdepth 1 -type d -name 'brainstorm-*' | sort > "$tmp_after_file"
new_tmp_dirs=$(comm -13 "$tmp_before_file" "$tmp_after_file")

new_tmp_count=0
tmp_pattern_ok="true"
while IFS= read -r dir; do
  [[ -z "$dir" ]] && continue
  new_tmp_count=$((new_tmp_count + 1))
  base="$(basename "$dir")"
  if ! [[ "$base" =~ ^brainstorm-[0-9]+-[0-9]+$ ]]; then
    tmp_pattern_ok="false"
  fi
done <<< "$new_tmp_dirs"

if [[ "$new_tmp_count" == "2" ]]; then
  pass "tmp mode keeps per-invocation dirs (two new dirs after two runs)"
else
  fail "tmp mode keeps per-invocation dirs (two new dirs after two runs)" \
       "expected 2 new /tmp/brainstorm-* dirs, found $new_tmp_count: $new_tmp_dirs"
fi

if [[ "$tmp_pattern_ok" == "true" ]]; then
  pass "tmp mode dirs follow the brainstorm-<pid>-<epoch> shape"
else
  fail "tmp mode dirs follow the brainstorm-<pid>-<epoch> shape" \
       "unexpected dir names: $new_tmp_dirs"
fi

# Remove only the dirs this test created.
while IFS= read -r dir; do
  [[ -z "$dir" ]] && continue
  rm -rf "$dir"
done <<< "$new_tmp_dirs"

echo ""
echo "--- start-server.sh ownership-proven kill on restart (real server) ---"

json_num_field() {
  printf '%s\n' "$1" | grep -o "\"$2\":[0-9][0-9]*" | head -1 | sed "s/\"$2\"://"
}

json_str_field() {
  printf '%s\n' "$1" | grep -o "\"$2\":\"[^\"]*\"" | head -1 | sed "s/\"$2\":\"//; s/\"\$//"
}

# Fresh project: earlier sections left stub-run state behind.
rm -rf "$TEST_DIR/project"
mkdir -p "$TEST_DIR/project"
real_state_dir="$TEST_DIR/project/.superpowers/brainstorm/server/state"

run_real_server() {
  MSYSTEM="" bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" 2>/dev/null
}

first_json="$(run_real_server)"
first_port="$(json_num_field "$first_json" port)"
first_screen_dir="$(json_str_field "$first_json" screen_dir)"
first_pid="$(tr -d '[:space:]' < "$real_state_dir/server.pid" 2>/dev/null || true)"

# Second start while the first server is still live: the start script must
# prove the pid in server.pid is really its server, kill it, and wait for it
# to die BEFORE starting the replacement — otherwise the replacement falls
# back to a random port because the old one still holds the preferred port.
second_json="$(run_real_server)"
second_port="$(json_num_field "$second_json" port)"
second_screen_dir="$(json_str_field "$second_json" screen_dir)"
second_pid="$(tr -d '[:space:]' < "$real_state_dir/server.pid" 2>/dev/null || true)"
if [[ -n "$second_pid" ]]; then
  SERVER_PIDS+=("$second_pid")
fi

# Leave nothing running even if an assertion below fails.
if [[ -n "$second_pid" ]] && kill -0 "$second_pid" 2>/dev/null; then
  kill "$second_pid" 2>/dev/null || true
fi

if [[ -n "$first_pid" && -n "$first_port" && -n "$first_screen_dir" ]] \
     && ! kill -0 "$first_pid" 2>/dev/null \
     && [[ "$second_port" == "$first_port" ]] \
     && [[ "$second_screen_dir" == "$first_screen_dir" ]]; then
  pass "restarting kills the previous live server and reuses its port"
else
  fail "restarting kills the previous live server and reuses its port" \
       "first pid '$first_pid' (alive: $(kill -0 "$first_pid" 2>/dev/null && echo yes || echo no)), first port '$first_port', second port '$second_port', screen_dir equal: $([[ "$first_screen_dir" == "$second_screen_dir" ]] && echo yes || echo no); JSONs: [$first_json] [$second_json]"
fi

echo ""
echo "--- start-server.sh does not kill an unrelated process ---"

# Fresh project again: the real-server section left a real (now dead) pid behind.
rm -rf "$TEST_DIR/project"
mkdir -p "$TEST_DIR/project"
state_dir="$TEST_DIR/project/.superpowers/brainstorm/server/state"
mkdir -p "$state_dir"

sleep 600 &
UNRELATED=$!
SERVER_PIDS+=("$UNRELATED")
printf '%s\n' "$UNRELATED" > "$state_dir/server.pid"
STALE_ID="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
printf '%s\n' "$STALE_ID" > "$state_dir/server-instance-id"

# The start legitimately rewrites both state files for the new server, so
# "the stale files were removed" is observable as: their current content no
# longer holds the stale values we planted.
cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "STUB_SERVER_STARTED"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

captured=$(
  PATH="$TEST_DIR/fake-bin:$PATH" \
    MSYSTEM="" \
    bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" --foreground 2>/dev/null || true
)

unrelated_alive="no"
kill -0 "$UNRELATED" 2>/dev/null && unrelated_alive="yes"
pid_after="$(tr -d '[:space:]' < "$state_dir/server.pid" 2>/dev/null || true)"
id_after="$(tr -d '[:space:]' < "$state_dir/server-instance-id" 2>/dev/null || true)"

if [[ "$unrelated_alive" == "yes" \
      && "$pid_after" != "$UNRELATED" \
      && "$id_after" != "$STALE_ID" ]]; then
  pass "does not kill an unrelated process"
else
  fail "does not kill an unrelated process" \
       "unrelated alive=$unrelated_alive, pid file now '$pid_after' (stale was $UNRELATED), id file now '$id_after' (stale was $STALE_ID); output: $captured"
fi

echo ""
echo "--- start-server.sh orphan sweep stops live pre-fix servers ---"

# Fresh project: the unrelated-process section left stub state behind.
rm -rf "$TEST_DIR/project"
mkdir -p "$TEST_DIR/project"

ORPHAN_SESSION_DIR="$TEST_DIR/project/.superpowers/brainstorm/12345-1700000000"
ORPHAN_STATE_DIR="$ORPHAN_SESSION_DIR/state"
ORPHAN_ID="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"

cat > "$TEST_DIR/fake-bin/node" <<'EOF'
#!/usr/bin/env bash
echo "STUB_SERVER_STARTED"
exit 0
EOF
chmod +x "$TEST_DIR/fake-bin/node"

# A decoy that survives until signalled and carries the instance id on its
# command line, exactly like a real pre-fix server. Must be real node: the
# fake stub exits at once and would make the ownership proof impossible.
launch_decoy() {
  # Invoked via command substitution on purpose: the substitution subshell
  # parents the decoy and exits at once, so the decoy is reparented to
  # launchd and reaped the moment it dies. A direct child of this test shell
  # could linger as a zombie instead, and `kill -0` succeeds on zombies,
  # which would break the dead/alive assertions below.
  # The `--` separator makes node treat the id as script argv (newer node
  # rejects unknown options) while the raw command line still carries
  # --brainstorm-server-id=<id>, which is all the ownership proof reads.
  node -e 'setInterval(()=>{},60000)' -- --brainstorm-server-id="$1" > /dev/null 2>&1 &
  echo $!
}

wait_for_decoy_argv() {
  local pid="$1" id="$2"
  for _ in {1..50}; do
    if ps -ww -p "$pid" -o command= 2>/dev/null | grep -q -- "--brainstorm-server-id=$id"; then
      return 0
    fi
    sleep 0.1
  done
  return 1
}

plant_orphan_state() {
  local pid="$1"
  mkdir -p "$ORPHAN_STATE_DIR"
  printf '{"type":"click","choice":"keepme"}\n' > "$ORPHAN_STATE_DIR/events"
  printf '%s\n' "$pid" > "$ORPHAN_STATE_DIR/server.pid"
  printf '%s\n' "$ORPHAN_ID" > "$ORPHAN_STATE_DIR/server-instance-id"
}

DECOY="$(launch_decoy "$ORPHAN_ID")"
SERVER_PIDS+=("$DECOY")

decoy_ready="no"
wait_for_decoy_argv "$DECOY" "$ORPHAN_ID" && decoy_ready="yes"

if [[ "$decoy_ready" != "yes" ]]; then
  kill -9 "$DECOY" 2>/dev/null || true
  fail "orphan sweep stops a live pre-fix server" \
       "decoy $DECOY never showed the orphan id on its command line"
else
  plant_orphan_state "$DECOY"
  captured=$(
    PATH="$TEST_DIR/fake-bin:$PATH" \
      MSYSTEM="" \
      bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" --foreground 2>/dev/null || true
  )

  decoy_alive="no"
  kill -0 "$DECOY" 2>/dev/null && decoy_alive="yes"

  if [[ "$decoy_alive" == "no" ]] \
       && [[ ! -f "$ORPHAN_STATE_DIR/server.pid" ]] \
       && [[ ! -f "$ORPHAN_STATE_DIR/server-instance-id" ]] \
       && echo "$captured" | grep -q "STUB_SERVER_STARTED"; then
    pass "orphan sweep stops a live pre-fix server"
  else
    fail "orphan sweep stops a live pre-fix server" \
         "decoy alive: $decoy_alive; pid file now: '$(cat "$ORPHAN_STATE_DIR/server.pid" 2>/dev/null || true)'; id file now: '$(cat "$ORPHAN_STATE_DIR/server-instance-id" 2>/dev/null || true)'; output: $captured"
  fi

  if [[ -d "$ORPHAN_SESSION_DIR" ]] \
       && grep -q "keepme" "$ORPHAN_STATE_DIR/events" 2>/dev/null; then
    pass "orphan sweep preserves the orphan directory and its events"
  else
    fail "orphan sweep preserves the orphan directory and its events" \
         "dir exists: $([[ -d "$ORPHAN_SESSION_DIR" ]] && echo yes || echo no); events: $(cat "$ORPHAN_STATE_DIR/events" 2>/dev/null || true)"
  fi

  # Leave nothing running even if an assertion above failed.
  if [[ "$decoy_alive" == "yes" ]]; then
    kill -9 "$DECOY" 2>/dev/null || true
  fi
fi

# Same orphan state, but the live process behind the pid carries a foreign
# id on its command line: the proof must fail closed and the sweep must not
# signal it or touch its state files.
FOREIGN_DECOY="$(launch_decoy "OTHER")"
SERVER_PIDS+=("$FOREIGN_DECOY")

captured=""
foreign_alive="no"
foreign_ready="no"
wait_for_decoy_argv "$FOREIGN_DECOY" "OTHER" && foreign_ready="yes"

if [[ "$foreign_ready" != "yes" ]]; then
  kill -9 "$FOREIGN_DECOY" 2>/dev/null || true
  fail "orphan sweep leaves provably-foreign pids alone" \
       "foreign decoy $FOREIGN_DECOY never showed its id on the command line"
else
  plant_orphan_state "$FOREIGN_DECOY"
  captured=$(
    PATH="$TEST_DIR/fake-bin:$PATH" \
      MSYSTEM="" \
      bash "$START_SCRIPT" --project-dir "$TEST_DIR/project" --foreground 2>/dev/null || true
  )

  kill -0 "$FOREIGN_DECOY" 2>/dev/null && foreign_alive="yes"
  pid_kept="$(tr -d '[:space:]' < "$ORPHAN_STATE_DIR/server.pid" 2>/dev/null || true)"
  id_kept="$(tr -d '[:space:]' < "$ORPHAN_STATE_DIR/server-instance-id" 2>/dev/null || true)"

  if [[ "$foreign_alive" == "yes" \
        && "$pid_kept" == "$FOREIGN_DECOY" \
        && "$id_kept" == "$ORPHAN_ID" ]] \
       && echo "$captured" | grep -q "STUB_SERVER_STARTED"; then
    pass "orphan sweep leaves provably-foreign pids alone"
  else
    fail "orphan sweep leaves provably-foreign pids alone" \
         "foreign decoy alive: $foreign_alive; pid file now: '$pid_kept' (planted $FOREIGN_DECOY); id file now: '$id_kept' (planted $ORPHAN_ID); output: $captured"
  fi

  # Leave nothing running even if an assertion above failed.
  if [[ "$foreign_alive" == "yes" ]]; then
    kill -9 "$FOREIGN_DECOY" 2>/dev/null || true
  fi
fi

echo ""
echo "--- Results: $passed passed, $failed failed ---"
if [[ $failed -gt 0 ]]; then
  exit 1
fi
