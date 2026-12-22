#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VIOLATIONS=0

report_violation() {
    printf '[BOUNDARY] %s\n' "$1" >&2
    VIOLATIONS=$((VIOLATIONS + 1))
}

check_imports() {
    local label="$1"
    local pattern="$2"
    local path="$3"
    local path_pattern="$4"
    local file
    local match

    while IFS= read -r file; do
        case "$file" in
            *.g.dart|*.config.dart) continue ;;
        esac
        while IFS= read -r match; do
            report_violation "$label: $file:$match"
        done < <(grep -nE "$pattern" "$file" || true)
    done < <(find "$path" -type f -path "$path_pattern" -name '*.dart')
}

check_imports \
    "domain imports a framework or outer layer" \
    '^import .*(dart:(io|ui)|package:flutter/|package:flutter_bloc/|package:isar_community/|/(data|presentation)/)' \
    lib/features '*/domain/*.dart'

check_imports \
    "data imports presentation" \
    '^import .*/presentation/' \
    lib/features '*/data/*.dart'

check_imports \
    "presentation imports persistence models or Isar" \
    '^import .*(/data/models/|package:isar_community/)' \
    lib/features '*/presentation/*.dart'

CORE_FEATURE_IMPORT_BASELINE=(
    "lib/core/database/database_module.dart"
    "lib/core/di/injection.config.dart"
    "lib/core/di/register_module.dart"
    "lib/core/integrations/csv/csv_export_service.dart"
    "lib/core/integrations/csv/csv_import_service.dart"
    "lib/core/integrations/health/health_service.dart"
    "lib/core/integrations/widgets/widget_sync_service.dart"
    "lib/core/presentation/navigation/app_router.dart"
    "lib/core/presentation/screens/biometric_shield_screen.dart"
)

while IFS= read -r file; do
    case "$file" in
        *.g.dart|*.config.dart) continue ;;
    esac

    allowed=false
    for baseline_file in "${CORE_FEATURE_IMPORT_BASELINE[@]}"; do
        if [[ "$file" == "$baseline_file" ]]; then
            allowed=true
            break
        fi
    done
    if [[ "$allowed" == true ]]; then
        continue
    fi

    while IFS= read -r match; do
        report_violation "core imports feature code: $file:$match"
    done < <(grep -nE '^(import|export) .*features/' "$file" || true)
done < <(find lib/core -type f -name '*.dart')

# Raw colors belong in the semantic theme tokens, not in UI code. The pattern
# requires a non-word character (or start of line) before "Colors" so legitimate
# AppColors.* token references are not flagged.
while IFS= read -r file; do
    case "$file" in
        *.g.dart) continue ;;
    esac

    while IFS= read -r match; do
        report_violation "presentation contains a raw color: $file:$match"
    done < <(
        grep -nE 'Color\(0x|(^|[^[:alnum:]_])Colors\.[A-Za-z]+' "$file" |
            grep -v 'Colors\.transparent' || true
    )
done < <(find lib -path '*/presentation/*' -type f -name '*.dart' \
    ! -path 'lib/core/presentation/theme/*')

if [[ "$VIOLATIONS" -gt 0 ]]; then
    printf 'Architecture boundary check failed with %s violation(s).\n' "$VIOLATIONS" >&2
    exit 1
fi

echo "Architecture boundaries are clean."
