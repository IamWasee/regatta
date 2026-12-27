#!/bin/sh
# Runs each named end-to-end test file on its own and prints one result line for it.
set -u
fail=0
for name in "$@"; do
  if [ ! -f "scripts/e2e/$name.test.mjs" ]; then
    echo "E2E_RESULT $name rc=99 seconds=0 error=missing-file"
    fail=1
    continue
  fi
  echo "E2E_BEGIN $name $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  start=$(python3 -c 'import time; print(time.time())')
  log="/tmp/regatta-e2e-proof-$name.log"
  env -u ELECTRON_RUN_AS_NODE node scripts/e2e/run.mjs "$name" >"$log" 2>&1
  rc=$?
  cat "$log"
  end=$(python3 -c 'import time; print(time.time())')
  seconds=$(python3 -c "print(f'{$end - $start:.1f}')")
  echo "E2E_RESULT $name rc=$rc seconds=$seconds"
  if [ "$rc" -ne 0 ]; then
    fail=1
  fi
done
exit "$fail"
