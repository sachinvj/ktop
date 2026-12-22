# ktop — Kubernetes resource inspector

A read-only Bash CLI for Kubernetes resource inspection and scheduling troubleshooting. Version 0.2.0. Designed for macOS (Bash 3.2+) and RHEL, Rocky, Oracle Linux and other Linux distributions.

## Requirements and installation

- Bash, awk, kubectl configured for your cluster, jq 1.6+.
- Metrics Server (or another Metrics API provider) for actual usage; curl and Prometheus for throttling only.
- Read access to pods across namespaces, nodes for node reports, and pods/nodes in metrics.k8s.io for usage. No write permissions required.

Install jq if missing: `brew install jq` on macOS or `sudo dnf install jq` on RHEL-family Linux (repository availability varies).

```sh
./install.sh
export PATH="$HOME/.local/bin:$PATH"
ktop --version
```
Add the PATH export to ~/.zshrc or ~/.bashrc as appropriate. Remove any older ktop shell function (`unset -f ktop` in Bash).

## Commands

| Command | Purpose |
|---|---|
| `ktop` | Pod usage, requests, explicit limits, node and totals |
| `ktop dmz1` | Filter by node substring |
| `ktop --nodes` | Node capacity, allocatable, usage and allocations |
| `ktop --pending` | Pending pods and PodScheduled condition messages |
| `ktop --missing-requests` | Containers missing CPU or memory requests |
| `ktop --overcommit` | Explicit regular-container limits as percent of allocatable |
| `ktop --throttling` | Five-minute CPU throttled-period percentage by container |
| `ktop --capacity` | Allocatable minus assigned active pod requests |
| `ktop --check` | Missing requests and regular-container limits audit |
| `ktop --recommend` | Snapshot-based review suggestions; not automatic sizing |
| `ktop --json` | JSON output, combinable with any report |

Examples: `ktop dmz1 --capacity --json`, `ktop --pending`, `watch -n 5 ktop dmz1` (Linux with watch). On macOS use `while true; do clear; ktop dmz1; sleep 5; done`.

## Throttling

Use a trusted Prometheus endpoint for the same cluster. For example, port-forward your Prometheus service in a separate terminal (adjust service name):

```sh
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090
```

```sh
KTOP_PROMETHEUS_URL=http://127.0.0.1:9090 ktop --throttling
```
Requires cAdvisor CFS period counters with namespace/pod/container labels. Empty results mean no matching series, not zero throttling. Percentage is throttled periods / total periods, not CPU time lost. Multi-cluster or duplicate scrape data may distort results. No built-in authentication options; use a trusted local port-forward.

## Accounting and limitations

CPU values are millicores, memory values MiB. N/A means missing metrics, not zero. Active pods include Pending and exclude Succeeded/Failed. Pod totals include requests for pods without metrics; metrics totals cover only measured pods. Requests include init-container peaks, restartable init sidecars, pod-level requests when present, and overhead. Limits are sums of explicitly configured regular-container limits only; zero does not imply a cap of zero, and these sums are not effective pod limits. Capacity is a snapshot, not a scheduler simulation; affinity, taints, volumes, pod count, in-place resizing and scheduler assumptions can affect placement. Verify against kubectl describe node. Missing requests audit checks container declarations even if pod-level resources exist. Recommendations require historical peak metrics and workload knowledge before acting. No changes are made to workloads. API snapshots may differ in time.

## Tests

`bash tests/test-ktop.sh` uses mocked API and Prometheus responses. GitHub Actions runs on Linux and macOS. Native RHEL/macOS and live-cluster validation are still required.


## Author & Support
For support, questions, or help using this Terraform OCI OKE module, please contact:

**Sachin Sharma**  
Linux & Cloud Infrastructure Architect  
Email: [sacn_sharma@yahoo.com](mailto:sacn_sharma@yahoo.com)  
LinkedIn https://www.linkedin.com/in/sachin-sharma-71542a1b7/  
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/sachin-sharma-71542a1b7/)


MIT license.
