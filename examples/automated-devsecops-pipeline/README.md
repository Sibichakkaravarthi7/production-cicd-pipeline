# Automated DevSecOps CI/CD Pipeline
A working Trivy JSON gate that fails on HIGH or CRITICAL vulnerabilities and misconfigurations. Tests cover blocking findings, clean reports and malformed input. The repository's lab workflow scans the Kubernetes examples and uploads the report.

Run `node --test gate.test.mjs` to test the gate. To inspect an actual report run `node gate.mjs trivy.json`. Scan generation requires Trivy.

Use this gate before image publication or deployment. SonarQube and Argo CD require separate service configuration and are not included in this lab. A passing scan covers the selected scanner scope, not every aspect of application security.
