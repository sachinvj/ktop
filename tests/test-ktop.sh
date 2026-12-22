#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/kubectl" <<'MOCK'
#!/usr/bin/env bash
case "$*" in
'get pods -A -o json') echo '{"items":[{"metadata":{"namespace":"lab","name":"mysql"},"spec":{"nodeName":"dmz1","containers":[{"name":"db","resources":{"requests":{"cpu":"50m","memory":"512Mi"},"limits":{"cpu":"75m","memory":"1Gi"}}}]},"status":{"phase":"Running"}},{"metadata":{"namespace":"lab","name":"pending"},"spec":{"containers":[{"name":"db"}]},"status":{"phase":"Pending","conditions":[{"type":"PodScheduled","status":"False","reason":"Unschedulable","message":"Insufficient cpu"}]}}]}' ;;
'get nodes -o json') echo '{"items":[{"metadata":{"name":"dmz1"},"status":{"capacity":{"cpu":"1","memory":"2Gi"},"allocatable":{"cpu":"1","memory":"2Gi"}}}]}' ;;
*metrics.k8s.io*v1beta1/pods) echo '{"items":[{"metadata":{"namespace":"lab","name":"mysql"},"containers":[{"usage":{"cpu":"8000000n","memory":"422Mi"}}]}]}' ;;
*metrics.k8s.io*v1beta1/nodes) echo '{"items":[{"metadata":{"name":"dmz1"},"usage":{"cpu":"100m","memory":"1Gi"}}]}' ;;
*) exit 1;; esac
MOCK
cat > "$tmp/curl" <<'MOCK'
#!/usr/bin/env bash
echo '{"status":"success","data":{"result":[{"metric":{"namespace":"lab","pod":"mysql","container":"db"},"value":[1,"12.5"]}]}}'
MOCK
chmod +x "$tmp/kubectl" "$tmp/curl"; export PATH="$tmp:$PATH" KTOP_PROMETHEUS_URL=http://mock
k="$root/bin/ktop"
"$k" dmz --json | jq -e '.totals.cpu_request_m==50 and .totals.cpu_used_m==8 and .totals.memory_request_mi==512'
"$k" --pending --json | jq -e '.rows[0].reason=="Unschedulable"'
"$k" --missing-requests --json | jq -e '.rows[0].cpu_missing'
"$k" --capacity --json | jq -e '.rows[0].cpu_available_m==950'
"$k" --overcommit --json | jq -e '.rows[0].cpu_limit_percent==7.5'
"$k" --nodes --json | jq -e '.rows[0].cpu_used_m==100'
"$k" --check --json | jq -e '.rows[0].pod=="pending"'
"$k" --recommend --json | jq -e '.rows|length==2'
"$k" --throttling --json | jq -e '.rows[0].throttled_period_percent==12.5'
"$k" dmz
"$root/install.sh" "$tmp/install path"
"$tmp/install path/ktop" --version | grep -q 0.2.0
echo 'Smoke tests passed'
