#!/usr/bin/env bats
# Run with: sudo bats tests/

setup() {
  work=$(mktemp -d)
  cp "$BATS_TEST_DIRNAME/../detect.sh" "$work/"
  mkdir -p "$work/baselines/current" "$work/output"
  echo "root" > "$work/baselines/current/uid0.txt"
  (cd "$work/baselines/current" && sha256sum -- *.txt > SHA256SUMS)
  cp "$work/baselines/current/uid0.txt" "$work/output/"
}

teardown() {
  rm -rf "$work"
}

@test "clean system exits 0" {
  run bash "$work/detect.sh"
  [ "$status" -eq 0 ]
}

@test "changed file is HIGH and exits 1" {
  echo "intruder" >> "$work/output/uid0.txt"
  run bash "$work/detect.sh"
  [ "$status" -eq 1 ]
  [[ "$output" == *"[HIGH] CHANGED: uid0.txt"* ]]
}

@test "missing file is reported" {
  rm "$work/output/uid0.txt"
  run bash "$work/detect.sh"
  [ "$status" -eq 1 ]
  [[ "$output" == *"MISSING: uid0.txt"* ]]
}

@test "new file is reported" {
  echo "test" > "$work/output/fake.txt"
  run bash "$work/detect.sh"
  [ "$status" -eq 1 ]
  [[ "$output" == *"[MEDIUM] NEW: fake.txt"* ]]
}

@test "tampered baseline exits 2" {
  echo "tampered" >> "$work/baselines/current/uid0.txt"
  run bash "$work/detect.sh"
  [ "$status" -eq 2 ]
}
