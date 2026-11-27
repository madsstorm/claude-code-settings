#!/usr/bin/env bash
# Process starts are expensive under Git Bash on Windows, so this script makes one jq call,
# one git call, and no command substitutions of its own functions (each would fork a subshell).
export LC_ALL=C

CYAN='\033[36m'; GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; BLUE='\033[34m'; RESET='\033[0m'

IFS=$'\x1f' read -r repo dir model used contexttokens five five_resets week week_resets effort < <(jq -j '
  def pct: if type == "number" then round else "" end;
  def epoch: if type == "number" then floor else "" end;
  [
    (.workspace.repo | if . then .owner + "/" + .name else "" end),
    (.workspace.current_dir // .cwd // ""),
    (.model.display_name // ""),
    (.context_window.used_percentage | pct),
    ([.context_window.current_usage.input_tokens, .context_window.current_usage.cache_creation_input_tokens, .context_window.current_usage.cache_read_input_tokens] | map(. // 0) | add),
    (.rate_limits.five_hour.used_percentage | pct),
    (.rate_limits.five_hour.resets_at | epoch),
    (.rate_limits.seven_day.used_percentage | pct),
    (.rate_limits.seven_day.resets_at | epoch),
    (.effort.level // "")
  ] | map(tostring) | join("\u001f")')

# Git repo (owner/name)
if [ -n "$repo" ]; then
  branch=""; staged=0; modified=0
  while IFS= read -r line; do
    case $line in
      "# branch.head "*)
        branch=${line#"# branch.head "}
        [ "$branch" = "(detached)" ] && branch="" ;;
      [12u]" "*)
        [ "${line:2:1}" != "." ] && staged=$(( staged + 1 ))
        [ "${line:3:1}" != "." ] && modified=$(( modified + 1 )) ;;
    esac
  done < <(git -C "$dir" --no-optional-locks status --porcelain=v2 --branch --untracked-files=no 2>/dev/null)

  branchstatus=""
  [ "$staged" -gt 0 ] && branchstatus="${branchstatus} ${GREEN}+${staged}${RESET}"
  [ "$modified" -gt 0 ] && branchstatus="${branchstatus} ${RED}~${modified}${RESET}"

  echo -e "${YELLOW}$repo ${CYAN}[$branch$branchstatus${CYAN}]${RESET}"
fi

# Sets $bar to a 10-cell block bar: filled cells = floor(pct/10)
make_bar() {
  local filled=$(( $1 / 10 )) i
  bar=""
  for (( i=0; i<filled; i++ )); do bar="${bar}█"; done
  for (( i=filled; i<10; i++ )); do bar="${bar}░"; done
}

parts=()

if [ -n "$effort" ]; then parts+=("[$model $effort]"); else parts+=("[$model]"); fi

if [ -n "$used" ]; then
  # Current context occupancy. Mirrors used_percentage, which is input-only:
  # input + cache_creation + cache_read (output_tokens are deliberately excluded).
  kilotokens=$(( contexttokens / 1000 ))
  make_bar "$used"

  # Color tracks model quality degradation, which scales with ABSOLUTE tokens
  # (attention dilution), not window fraction. So absolute is the primary signal;
  # the percent test is a safety net for small windows where the absolute
  # thresholds would never trip before the window is exhausted. Color = the more
  # severe of the two. Independent of rate_bar.
  #
  # Thresholds are tolerance dials, not a measured cliff: degradation is gradual
  # and task-dependent (NoLiMa shows it from single-digit-K on adversarial recall;
  # Chroma shows Opus 4 degrades slowest, no clean boundary). 100k/250k keeps the
  # bar from crying wolf on Opus while still warning before the under-measured
  # deep end (>113k is essentially untested in public benchmarks).
  if [ "$kilotokens" -ge 250 ] || [ "$used" -ge 85 ]; then BAR_COLOR="$RED"
  elif [ "$kilotokens" -ge 100 ] || [ "$used" -ge 70 ]; then BAR_COLOR="$YELLOW"
  else BAR_COLOR="$GREEN"; fi

  parts+=("${BAR_COLOR}${bar} ${kilotokens}k (${used}%)${RESET}")
fi

# Sets $duration
format_duration() {
  local secs=$1
  if [ "$secs" -le 0 ]; then duration="0m"; return; fi
  local days=$(( secs / 86400 ))
  local hours=$(( (secs % 86400) / 3600 ))
  local mins=$(( (secs % 3600) / 60 ))
  if [ "$days" -gt 0 ]; then duration="${days}d${hours}h"
  elif [ "$hours" -gt 0 ]; then duration="${hours}h${mins}m"
  else duration="${mins}m"; fi
}

# Rate-limit color by BURN PACE, not raw usage: a budget meant to be spent is
# only worrying if you're on track to exhaust it before the window resets.
# pace = used% / elapsed%, where elapsed% = (window - remaining) / window * 100.
# Integer-only: ratio >= R  <=>  used*window >= R*100*elapsed.
#   yellow at 1.2x pace, red at 1.5x. Below a 10% floor, low usage is never at risk.
# Sets $color
pace_color() {
  local used=$1 window=$2 remaining=$3
  if [ "$used" -lt 10 ]; then color="$GREEN"; return; fi
  [ "$remaining" -lt 0 ] && remaining=0
  [ "$remaining" -gt "$window" ] && remaining=$window
  local elapsed=$(( window - remaining ))
  if [ "$elapsed" -le 0 ]; then color="$GREEN"; return; fi
  if [ $(( used * window )) -ge $(( 150 * elapsed )) ]; then color="$RED"
  elif [ $(( used * window )) -ge $(( 120 * elapsed )) ]; then color="$YELLOW"
  else color="$GREEN"; fi
}

# Appends one rate-limit bar to $parts
add_rate_bar() {
  local pct_int=$1 name=$2 window=$3 resets=$4
  local label=$name remaining=""
  if [ -n "$resets" ]; then
    remaining=$(( resets - now ))
    format_duration "$remaining"
    label="$duration/$name"
  fi
  make_bar "$pct_int"
  if [ -n "$remaining" ]; then
    pace_color "$pct_int" "$window" "$remaining"
  else
    # No reset time available: fall back to raw usage with high cutoffs.
    if [ "$pct_int" -ge 90 ]; then color="$RED"
    elif [ "$pct_int" -ge 75 ]; then color="$YELLOW"
    else color="$GREEN"; fi
  fi
  parts+=("${color}${bar} ${label}${RESET}")
}

printf -v now '%(%s)T' -1

[ -n "$five" ] && add_rate_bar "$five" "5h" 18000 "$five_resets"
[ -n "$week" ] && add_rate_bar "$week" "7d" 604800 "$week_resets"

echo -e "${parts[*]}"
