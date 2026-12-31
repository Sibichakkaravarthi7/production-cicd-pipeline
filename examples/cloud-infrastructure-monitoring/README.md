# Cloud Infrastructure and Monitoring
Two independently runnable components demonstrate AWS network provisioning and a local monitoring stack. Terraform creates a VPC, private subnet and empty default security group. Compose runs Prometheus and Grafana with a provisioned datasource and persistent volumes. The monitoring stack initially scrapes Prometheus itself.

## Local monitoring
Set GRAFANA_ADMIN_PASSWORD in your shell to a unique password, then run `docker compose up -d`. Visit http://localhost:3000 and sign in as admin. Explore the Prometheus datasource and query `up`. Prometheus is at http://localhost:9090. Both ports bind to localhost.
Stop with `docker compose down`. Volumes remain for the next start.

## AWS network
```sh
terraform init
terraform validate
terraform plan
```
AWS credentials and an account are required for plan/apply. Review the plan before `terraform apply`. This configuration does not deploy monitoring into AWS or expose a public service. No infrastructure is provisioned by CI. Delete only the resources managed by this directory with `terraform destroy` when finished.
