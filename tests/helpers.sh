#!/usr/bin/env bash

assert_eq() {
  local got="$1" expected="$2" msg="${3:-assert_eq}"
  if [[ "$got" != "$expected" ]]; then
    echo "FAIL: ${msg} (got='${got}' expected='${expected}')" >&2
    exit 1
  fi
}

assert_contains() {
  local haystack="$1" needle="$2" msg="${3:-assert_contains}"
  if [[ "$haystack" != *"$needle"* ]]; then
    echo "FAIL: ${msg} (missing '${needle}' in '${haystack}')" >&2
    exit 1
  fi
}

pass() {
  echo "PASS: $1"
}
