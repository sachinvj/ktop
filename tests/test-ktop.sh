#!/usr/bin/env bash
set -euo pipefail
cat "$KTOP_TEST_DIR/prometheus.json"
MOCK

    chmod +x "$tmp/kubectl" "$tmp/curl"
    export KTOP_TEST_DIR="$tmp"
    export PATH="$tmp:$PATH"
    export KTOP_PROMETHEUS_URL=http://mock
}

# 3. Individual test cases
test_pod_resources() {
    "$k" dmz --json | jq -e '
        .totals.cpu_request_m == 50 and
        .totals.cpu_used_m == 8 and
        .totals.memory_request_mi == 512
    ' > /dev/null
}

test_pending() {
    "$k" --pending --json | jq -e '
        .rows[0].reason == "Unschedulable"
    ' > /dev/null
}

test_missing_requests() {
    "$k" --missing-requests --json | jq -e '
        .rows[0].cpu_missing
    ' > /dev/null
}

test_capacity() {
    "$k" --capacity --json | jq -e '
        .rows[0].cpu_available_m == 950
    ' > /dev/null
}

test_overcommit() {
    "$k" --overcommit --json | jq -e '
        .rows[0].cpu_limit_percent == 7.5
    ' > /dev/null
}

test_nodes() {
    "$k" --nodes --json | jq -e '
        .rows[0].cpu_used_m == 100
    ' > /dev/null
}

test_check() {
    "$k" --check --json | jq -e '
        .rows[0].pod == "pending"
    ' > /dev/null
}

test_recommend() {
    "$k" --recommend --json | jq -e '
        (.rows | length) == 2
    ' > /dev/null
}

test_throttling() {
    "$k" --throttling --json | jq -e '
        .rows[0].throttled_period_percent == 12.5
    ' > /dev/null
}

test_formatting() {
    "$k" dmz > "$tmp/output" || return 1
    grep -Eq '^NAMESPACE +POD +CPU-USED +CPU-REQ +CPU-LIMIT +MEM-USED +MEM-REQ +MEM-LIMIT +NODE$' "$tmp/output" || return 1
    grep -Eq '^lab +mysql +8m +50m +75m +422Mi +512Mi +1Gi +dmz1$' "$tmp/output" || return 1
    grep -Eq '^TOTAL +1-pods +8m +50m +75m +422Mi +512Mi +1Gi +dmz$' "$tmp/output"
}

test_missing_metrics() {
    "$k" > "$tmp/output" || return 1
    grep -Eq '^lab +pending +N/A +<none> +<none> +N/A +<none> +<none> +unscheduled$' "$tmp/output" || return 1
    grep -q 'Metrics coverage: 1/2 pods' "$tmp/output"
}

test_installation() {
    local destination="$tmp/install path"
    local expected actual
    "$root/install.sh" "$destination" > /dev/null || return 1
    expected=$("$k" --version) || return 1
    actual=$("$destination/ktop" --version) || return 1
    [[ "$actual" == "$expected" ]] || return 1
    "$destination/ktop" dmz --json | jq -e '.totals.cpu_request_m == 50' > /dev/null
}

# 4. Test runner
run_test() {
    local name="$1"
    local test_function="$2"
    if "$test_function"; then
        printf 'PASS  %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL  %s\n' "$name" >&2
        failed=$((failed + 1))
    fi
}

# 5. Main execution
main() {
    setup_mocks
    run_test "Pod resources" test_pod_resources
    run_test "Pending" test_pending
    run_test "Missing requests" test_missing_requests
    run_test "Capacity" test_capacity
    run_test "Overcommit" test_overcommit
    run_test "Nodes" test_nodes
    run_test "Check" test_check
    run_test "Recommend" test_recommend
    run_test "Throttling" test_throttling
    run_test "Human-readable table and totals" test_formatting
    run_test "Missing metrics and coverage" test_missing_metrics
    run_test "Standalone installation and version" test_installation

    printf '\nTests: %s passed, %s failed\n' "$passed" "$failed"
    [[ "$failed" -eq 0 ]]
}

main "$@"