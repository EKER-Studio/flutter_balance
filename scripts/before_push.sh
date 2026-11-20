#!/usr/bin/env bash

# ==============================================================================
# Script Name: before_push.sh
# Description: Comprehensive static verification and test execution pipeline.
# Guidance: Run this script prior to freezing code or pushing to remote branches.
# ==============================================================================

# Exit immediately if a command exits with a non-zero status,
# treat unset variables as an error, and catch failures in pipelines.
set -euo pipefail

# Define ANSI color codes for rich console formatting
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Track script execution time
START_TIME=$(date +%s)

log_info() {
    echo -e "${BLUE}🚀 [INFO]${NC} $1"
}

log_step() {
    echo -e "\n${YELLOW}⚙️  [STEP $1]${NC} $2"
}

log_success() {
    echo -e "${GREEN}✅ [SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}❌ [ERROR]${NC} $1"
}

# Trap unexpected errors to display a clean failure message
error_handler() {
    log_error "Verification pipeline failed at the last executed command."
    exit 1
}
trap error_handler ERR

log_info "Launching comprehensive pre-push verification pipeline..."

# ------------------------------------------------------------------------------
log_step "1" "Fetching workspace dependencies..."
# ------------------------------------------------------------------------------
flutter pub get > /dev/null
log_success "Dependencies resolved."

# ------------------------------------------------------------------------------
log_step "2" "Generating localization files (i18n)..."
# ------------------------------------------------------------------------------
flutter gen-l10n > /dev/null
log_success "Localization classes generated successfully."

# ------------------------------------------------------------------------------
log_step "3" "Regenerating code declarations (Build Runner)..."
# ------------------------------------------------------------------------------
dart run build_runner build
log_success "Code generation completed."

# ------------------------------------------------------------------------------
log_step "4" "Verifying code formatting standards..."
# ------------------------------------------------------------------------------
# Ensures the code strictly obeys Dart formatting guidelines
dart format lib test integration_test test_driver
if ! dart format --set-exit-if-changed lib test integration_test test_driver > /dev/null; then
    log_error "Dart formatter found files that still need formatting."
    exit 1
fi
log_success "All Dart files are formatted."

# ------------------------------------------------------------------------------
log_step "5" "Executing static analysis (Linter)..."
# ------------------------------------------------------------------------------
# Evaluates project architecture against analysis_options.yaml rules
flutter analyze
log_success "Static analysis passed with zero warnings or errors."

# ------------------------------------------------------------------------------
log_step "6" "Checking architecture boundaries..."
# ------------------------------------------------------------------------------
bash scripts/check_boundaries.sh
log_success "Architecture boundary checks passed."

# ------------------------------------------------------------------------------
log_step "7" "Running tests and enforcing the coverage threshold..."
# ------------------------------------------------------------------------------
bash scripts/coverage.sh
log_success "All automated tests passed and coverage meets the threshold."

# ------------------------------------------------------------------------------
log_step "8" "Checking Android build integrity (Debug APK)..."
# ------------------------------------------------------------------------------
flutter build apk --debug || { echo "❌ [FAIL] Android build failed."; exit 1; }
log_success "Android build completed successfully. Debug APK generated at build/app/outputs/flutter-apk/app-debug.apk."

# ==============================================================================
# Pipeline Completion
# ==============================================================================
END_TIME=$(date +%s)
ELAPSED_DURATION=$((END_TIME - START_TIME))

echo -e "\n=============================================================================="
log_success "All verification phases passed successfully! Codebase is ready for push."
log_info "Total execution duration: ${ELAPSED_DURATION} seconds."
echo -e "=============================================================================="
