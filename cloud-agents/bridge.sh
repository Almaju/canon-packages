#!/usr/bin/env bash
# The bridge between a host server and the Claude and Codex command lines,
# which a Canon program cannot run itself. Every session works in the
# provider's cloud: this script only starts sessions and writes to them.
# The contract is in README.md. Needs AGENTS_URL, AGENTS_TOKEN, curl and jq.
set -u -o pipefail
auth="Authorization: Bearer $AGENTS_TOKEN"

report() {
    curl -sS -o /dev/null -H "$auth" --data-binary @- "$AGENTS_URL/$1"
}

codex_events() {
    while IFS= read -r event; do
        thread=$(jq -r 'select(.type == "thread.started") | .thread_id' <<<"$event")
        answer=$(jq -r 'select(.type == "item.completed") | .item | select(.phase == "final_answer") | .text' <<<"$event")
        [ -n "$thread" ] && [ "$1" = launch ] && printf %s "$thread" | report "session/$2"
        [ -n "$answer" ] && printf %s "$answer" | report "answer/$2"
    done
    return 0
}

codex_launch() {
    dir=.
    if [ "$4" != - ]; then
        dir="${TMPDIR:-/tmp}/cloud-agents/$4"
        [ -d "$dir/.git" ] || { git init -q -b main "$dir" && git -C "$dir" remote add origin "https://github.com/$4.git"; }
    fi
    (cd "$dir" && codex exec --cloud --json "$3") 2>"/tmp/codex-$1.err" | codex_events launch "$2" ||
        tail -c 2000 "/tmp/codex-$1.err" | report "failed/$1"
}

codex_write() {
    codex exec resume --cloud --json "$3" "$4" 2>"/tmp/codex-m$1.err" | codex_events write "$2" &&
        report "sent/$1" </dev/null ||
        tail -c 2000 "/tmp/codex-m$1.err" | report "unsent/$1"
}

claude_write() {
    if out=$(claude -p "$4" --cloud "$3" --output-format json 2>"/tmp/claude-m$1.err"); then
        report "sent/$1" </dev/null
        answer=$(jq -r '.result // empty' <<<"$out" 2>/dev/null)
        [ -n "$answer" ] && printf %s "$answer" | report "answer/$2"
    else
        { printf %s "$out"; tail -c 2000 "/tmp/claude-m$1.err"; } | report "unsent/$1"
    fi
}

claude_quota() {
    token=$(jq -r '.claudeAiOauth.accessToken // empty' "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/.credentials.json") &&
        [ -n "$token" ] &&
        curl -fsS -m 20 -H "Authorization: Bearer $token" -H "anthropic-beta: oauth-2025-04-20" \
            https://api.anthropic.com/api/oauth/usage |
        jq -r '[.five_hour.utilization, .seven_day.utilization, 0] | map(select(. != null)) | max | floor'
}

codex_quota() {
    { printf '%s\n' '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"cloud-agents","version":"0"}}}' \
        '{"method":"initialized"}' '{"id":2,"method":"account/rateLimits/read"}'; sleep 15; } |
        timeout 20 codex app-server 2>/dev/null |
        jq -r 'select(.id == 2) | .result // empty | if .ordinaryUsageAllowed == false then 100
            else [.rateLimits.primary.usedPercent, .rateLimits.secondary.usedPercent, 0] | map(select(. != null)) | max | floor end'
}

quotas() {
    while :; do
        for agent in claude codex; do
            used=$("${agent}_quota" 2>/dev/null)
            [ -n "$used" ] && printf %s "$used" | report "quota/$agent"
        done
        sleep 600
    done
}

quotas &

while sleep "${AGENTS_EVERY:-5}"; do
    job=$(curl -sS -H "$auth" "$AGENTS_URL/next") || continue
    [ -n "$job" ] || continue
    read -r kind id agent session run <<<"${job%%$'\n'*}"
    text=${job#*$'\n'}
    case "$kind $agent" in
    "run codex") codex_launch "$id" "$run" "$text" "$session" & ;;
    "message codex") codex_write "$id" "$run" "$session" "$text" & ;;
    "message claude") claude_write "$id" "$run" "$session" "$text" ;;
    esac
done
