#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
REPORT_PATH=""
LOG_PATH=""
APP_SUPPORT_DIR=""
ISOLATED=0
KEEP_RUNNING=0
LAUNCH_TIMEOUT=30

usage() {
  cat <<'EOF'
Usage: scripts/qa/live-ui-smoke.sh [options]

Launch RoleForge, drive a small set of macOS UI smoke checks through
System Events, and write a markdown report.

Options:
  --isolated              Launch with a temporary ROLEFORGE_APP_SUPPORT_DIR.
  --app-support-dir PATH  Launch with an explicit ROLEFORGE_APP_SUPPORT_DIR.
  --report PATH           Write the markdown report to PATH.
  --log PATH              Write the app launch log to PATH.
  --keep-running          Leave the app running after the smoke pass.
  --timeout SECONDS       Wait up to SECONDS for RoleForge to appear. Default: 30.
  --help                  Show this message.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --isolated)
      ISOLATED=1
      shift
      ;;
    --app-support-dir)
      APP_SUPPORT_DIR="$2"
      shift 2
      ;;
    --report)
      REPORT_PATH="$2"
      shift 2
      ;;
    --log)
      LOG_PATH="$2"
      shift 2
      ;;
    --keep-running)
      KEEP_RUNNING=1
      shift
      ;;
    --timeout)
      LAUNCH_TIMEOUT="$2"
      shift 2
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -n "$APP_SUPPORT_DIR" && "$ISOLATED" -eq 1 ]]; then
  echo "Use either --isolated or --app-support-dir, not both." >&2
  exit 1
fi

timestamp="$(date +%Y%m%d-%H%M%S)"

if [[ -z "$REPORT_PATH" ]]; then
  REPORT_PATH="$ROOT_DIR/.build/live-ui-smoke-$timestamp.md"
fi

if [[ -z "$LOG_PATH" ]]; then
  LOG_PATH="$ROOT_DIR/.build/live-ui-smoke-$timestamp.log"
fi

mkdir -p "$(dirname "$REPORT_PATH")" "$(dirname "$LOG_PATH")"

if [[ "$ISOLATED" -eq 1 ]]; then
  APP_SUPPORT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/roleforge-ui-smoke.XXXXXX")"
elif [[ -n "$APP_SUPPORT_DIR" ]]; then
  mkdir -p "$APP_SUPPORT_DIR"
fi

cleanup() {
  if [[ "$KEEP_RUNNING" -eq 0 ]]; then
    killall RoleForge >/dev/null 2>&1 || true
  fi

  if [[ "$ISOLATED" -eq 1 && -n "$APP_SUPPORT_DIR" ]]; then
    rm -rf "$APP_SUPPORT_DIR"
  fi
}

trap cleanup EXIT

if ! osascript -e 'tell application "System Events" to UI elements enabled' >/dev/null; then
  echo "System Events accessibility is not enabled. Grant accessibility access before running this smoke pass." >&2
  exit 1
fi

killall RoleForge >/dev/null 2>&1 || true
sleep 1

launch_cmd=(swift run RoleForge)
if [[ -n "$APP_SUPPORT_DIR" ]]; then
  ROLEFORGE_APP_SUPPORT_DIR="$APP_SUPPORT_DIR" "${launch_cmd[@]}" >"$LOG_PATH" 2>&1 &
else
  "${launch_cmd[@]}" >"$LOG_PATH" 2>&1 &
fi
launcher_pid=$!

wait_for_roleforge() {
  local deadline=$((SECONDS + LAUNCH_TIMEOUT))
  while (( SECONDS < deadline )); do
    if [[ "$(osascript -e 'tell application "System Events" to exists process "RoleForge"' 2>/dev/null)" == "true" ]]; then
      return 0
    fi
    sleep 1
  done
  return 1
}

wait_for_window() {
  local deadline=$((SECONDS + LAUNCH_TIMEOUT))
  while (( SECONDS < deadline )); do
    if [[ "$(osascript -e 'tell application "System Events" to tell process "RoleForge" to (count of windows)' 2>/dev/null || echo 0)" != "0" ]]; then
      return 0
    fi
    sleep 1
  done
  return 1
}

if ! wait_for_roleforge; then
  echo "RoleForge did not appear within ${LAUNCH_TIMEOUT}s. See $LOG_PATH for details." >&2
  exit 1
fi

if ! wait_for_window; then
  echo "RoleForge launched but no window appeared within ${LAUNCH_TIMEOUT}s. See $LOG_PATH for details." >&2
  exit 1
fi

front_window_name() {
  osascript -e 'tell application "System Events" to tell process "RoleForge" to get name of window 1'
}

sidebar_rows() {
  osascript <<'EOF'
tell application "System Events"
  tell process "RoleForge"
    tell window 1
      tell group 1
        tell splitter group 1
          tell group 1
            tell scroll area 1
              tell outline 1
                set output to ""
                set rowIndex to 1
                repeat with r in rows
                  set rowTexts to value of every static text of UI elements of r
                  set output to output & rowIndex & ":" & rowTexts & linefeed
                  set rowIndex to rowIndex + 1
                end repeat
                return output
              end tell
            end tell
          end tell
        end tell
      end tell
    end tell
  end tell
end tell
EOF
}

select_sidebar_row() {
  local row_index="$1"
  osascript <<EOF
tell application "System Events"
  tell process "RoleForge"
    tell window 1
      tell group 1
        tell splitter group 1
          tell group 1
            tell scroll area 1
              tell outline 1
                select row ${row_index}
              end tell
            end tell
          end tell
        end tell
      end tell
    end tell
  end tell
end tell
delay 0.3
EOF
}

middle_list_rows() {
  osascript <<'EOF'
tell application "System Events"
  tell process "RoleForge"
    tell window 1
      tell group 1
        tell splitter group 1
          tell group 2
            tell scroll area 1
              tell outline 1
                set output to ""
                set rowIndex to 1
                repeat with r in rows
                  set rowTexts to value of every static text of UI elements of r
                  set output to output & rowIndex & ":" & rowTexts & linefeed
                  set rowIndex to rowIndex + 1
                end repeat
                return output
              end tell
            end tell
          end tell
        end tell
      end tell
    end tell
  end tell
end tell
EOF
}

detail_static_text() {
  osascript <<'EOF'
tell application "System Events"
  tell process "RoleForge"
    tell window 1
      tell group 1
        tell splitter group 1
          tell group 3
            set output to ""
            try
              set output to output & (value of every static text as text) & linefeed
            end try
            if (count of scroll areas) > 0 then
              tell scroll area 1
                try
                  set output to output & (value of every static text as text) & linefeed
                end try
              end tell
            end if
            return output
          end tell
        end tell
      end tell
    end tell
  end tell
end tell
EOF
}

write_section() {
  local title="$1"
  local body="$2"
  {
    echo "## $title"
    echo
    echo '```text'
    printf '%s\n' "$body"
    echo '```'
    echo
  } >>"$REPORT_PATH"
}

{
  echo "# RoleForge Live UI Smoke Report"
  echo
  echo "- Date: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
  echo "- Project root: $ROOT_DIR"
  echo "- Front window: $(front_window_name)"
  echo "- Launcher PID: $launcher_pid"
  echo "- App log: $LOG_PATH"
  if [[ -n "$APP_SUPPORT_DIR" ]]; then
    echo "- App support dir: $APP_SUPPORT_DIR"
  else
    echo "- App support dir: default persisted state"
  fi
  echo
} >"$REPORT_PATH"

write_section "Sidebar Rows" "$(sidebar_rows)"

select_sidebar_row 2
write_section "Dashboard" "$(detail_static_text)"

select_sidebar_row 7
write_section "Analytics" "$(detail_static_text)"

select_sidebar_row 8
write_section "Settings" "$(detail_static_text)"

select_sidebar_row 6
write_section "Templates List" "$(middle_list_rows)"

select_sidebar_row 4
write_section "Applications List" "$(middle_list_rows)"

echo "Wrote live UI smoke report to $REPORT_PATH"
