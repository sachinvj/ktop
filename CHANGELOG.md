# Changelog

## 0.1.1
- Portable temporary directory creation and AWK table formatting; removed column dependency.
- macOS and RHEL installation guidance, version flag and cross-platform CI.

## 0.1.0
- Initial standalone CLI with node filtering, CPU sorting and resource totals.
- User-local installer and mocked smoke test.

## 0.2.0
- Added node, pending, missing-request, overcommit, throttling, capacity, audit, recommendation and JSON reports.
- Uses jq for structured API data and includes active pods without metrics in request totals.
- Added optional Prometheus throttling diagnostics and mocked tests for each report.
