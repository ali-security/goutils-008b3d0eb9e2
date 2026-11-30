#!/usr/bin/env bash
# Runs the goutils test suite (`go test -v`, as upstream's .travis.yml does)
# once per Go release of the upstream Travis matrix, inside ONE Travis job.
# Called from .travis.yml with the working directory set to the package's
# GOPATH import path ($GOPATH/src/github.com/Masterminds/goutils).
set -uo pipefail

versions=(1.6.4 1.7.6 1.8.7 1.10.6 1.11.2)
results=()
overall=0

for v in "${versions[@]}"; do
  root="$HOME/sdk/go$v"
  mkdir -p "$root"
  if ! curl -fsSL "https://dl.google.com/go/go$v.linux-amd64.tar.gz" | tar -xz -C "$root" --strip-components=1; then
    echo "could not install go$v"
    results+=("go$v: INSTALL FAILED")
    overall=1
    continue
  fi
  log="$HOME/go-test-$v.log"
  echo "================ go test -v with $(GOROOT="$root" "$root/bin/go" version) ================"
  GOROOT="$root" PATH="$root/bin:$PATH" go test -v 2>&1 | tee "$log"
  rc=${PIPESTATUS[0]}
  pass=$(grep -c -- '--- PASS' "$log")
  fail=$(grep -c -- '--- FAIL' "$log")
  skip=$(grep -c -- '--- SKIP' "$log")
  results+=("go$v: exit $rc, $pass passed, $fail failed, $skip skipped")
  if [ "$rc" -ne 0 ]; then
    overall=1
  fi
done

echo "================ go test summary (all Go versions) ================"
printf '%s\n' "${results[@]}"
exit "$overall"
