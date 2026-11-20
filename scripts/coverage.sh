#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

COVERAGE_MIN="${COVERAGE_MIN:-95}"
RUN_TESTS=1

for arg in "$@"; do
    case "$arg" in
        --no-run) RUN_TESTS=0 ;;
        *)
            echo "Unknown argument: $arg" >&2
            echo "Usage: $0 [--no-run]" >&2
            exit 2
            ;;
    esac
done

if ! awk -v minimum="$COVERAGE_MIN" \
    'BEGIN { exit !(minimum ~ /^[0-9]+([.][0-9]+)?$/ && minimum >= 0 && minimum <= 100) }'; then
    echo "COVERAGE_MIN must be a number between 0 and 100." >&2
    exit 2
fi

if [[ "$RUN_TESTS" -eq 1 ]]; then
    flutter test --coverage --exclude-tags "golden,screenshot"
fi

LCOV_FILE="coverage/lcov.info"
FILTERED_FILE="coverage/lcov.filtered.info"

if [[ ! -f "$LCOV_FILE" ]]; then
    echo "Missing $LCOV_FILE; cannot verify coverage." >&2
    exit 1
fi

awk '
    /^SF:/ {
        skip = ($0 ~ /\.g\.dart/ || $0 ~ /app_localizations.*\.dart/)
    }
    !skip { print }
' "$LCOV_FILE" > "$FILTERED_FILE"

TOTAL_LF=$(awk -F: '/^LF:/ { total += $2 } END { print total + 0 }' "$FILTERED_FILE")
TOTAL_LH=$(awk -F: '/^LH:/ { total += $2 } END { print total + 0 }' "$FILTERED_FILE")

if [[ "$TOTAL_LF" -le 0 ]]; then
    echo "Filtered coverage report contains no executable lines." >&2
    exit 1
fi

PERCENTAGE=$(awk -v hit="$TOTAL_LH" -v total="$TOTAL_LF" \
    'BEGIN { printf "%.2f", (hit / total) * 100 }')

echo "Filtered line coverage: ${PERCENTAGE}% (${TOTAL_LH}/${TOTAL_LF})"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    {
        echo "### Test Coverage Summary"
        echo "| Metric | Value |"
        echo "| :--- | :--- |"
        echo "| Line coverage | \`${PERCENTAGE}%\` |"
        echo "| Lines hit / total | \`${TOTAL_LH}\` / \`${TOTAL_LF}\` |"
    } >> "$GITHUB_STEP_SUMMARY"
fi

BELOW_MINIMUM=$(awk -v percentage="$PERCENTAGE" -v minimum="$COVERAGE_MIN" \
    'BEGIN { print (percentage < minimum) ? 1 : 0 }')

if [[ "$BELOW_MINIMUM" -eq 1 ]]; then
    if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
        echo "| Status | FAIL — below \`${COVERAGE_MIN}%\` threshold |" \
            >> "$GITHUB_STEP_SUMMARY"
    fi
    echo "Line coverage ${PERCENTAGE}% is below the required ${COVERAGE_MIN}%." >&2
    exit 1
fi

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    echo "| Status | PASS (≥ \`${COVERAGE_MIN}%\`) |" \
        >> "$GITHUB_STEP_SUMMARY"
fi
echo "Coverage meets the ${COVERAGE_MIN}% threshold."
