#!/bin/sh
# SessionEnd hook: そのセッションの worktree 用に作った iOS シミュレータ (名前が "tmp-<worktree名>-") を削除する。
# 名前の規約は memory の reference_native_sim_use_dedicated_device を参照。
# /clear と /resume でもセッションは終わるが、作業は続くので消さない。
set -u

input=$(cat)
reason=$(printf '%s' "$input" | jq -r '.reason // empty')
case "$reason" in clear|resume) exit 0 ;; esac

cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
[ -n "$cwd" ] || exit 0
root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$cwd")
prefix="tmp-$(basename "$root")-"

command -v xcrun >/dev/null 2>&1 || exit 0
xcrun simctl list devices --json 2>/dev/null |
  jq -r --arg p "$prefix" '.devices[][] | select(.name | startswith($p)) | .udid' |
  while read -r udid; do
    xcrun simctl shutdown "$udid" >/dev/null 2>&1
    xcrun simctl delete "$udid"
  done
exit 0
