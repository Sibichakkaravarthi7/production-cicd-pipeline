# Production-style CI/CD pipeline

Deploy a release monitor to Google Kubernetes Engine. The browser polls a read-only endpoint showing the serving pod, commit, uptime and response time. This makes it easy to see what changed after a rollout.

```text
Pull request → Node tests → Terraform validation → Docker smoke test → Kubernetes schema check
Main branch → same checks → tested image archive → Artifact Registry → GKE Autopilot
                                                                  ↳ verify commit or restore prior image
```

### Run locally

Run `node --test` and `node main.mjs` with Node 24. Open http://localhost:8080. To run as a container instead:

```sh
docker build --build-arg REVISION="$(git rev-parse HEAD)" -t monitor .
docker run --rm --read-only -p 127.0.0.1:8080:8080 monitor
```

### Provision a sandbox

Use a dedicated billing-enabled Google Cloud project. GKE, networking, compute and storage can incur charges. Install Terraform, gcloud, kubectl and the GKE auth plugin. The provisioning identity needs access to enable services, provision the resources in `infra/` and administer the new cluster. Keep the Terraform state private and backed up.

```sh
gcloud auth login
gcloud auth application-default login
export TF_VAR_project=your-project-id
terraform -chdir=infra init
terraform -chdir=infra plan
terraform -chdir=infra apply
REGION=$(terraform -chdir=infra output -raw region)
ACCOUNT=$(terraform -chdir=infra output -raw delivery_account)
gcloud container clusters get-credentials release-lab --region "$REGION" --project "$TF_VAR_project"
sed "s/DELIVERY_ACCOUNT/$ACCOUNT/g" k8s/bootstrap.yaml | kubectl apply -f -
```

The bootstrap applies the namespace and scoped RBAC once as a cluster admin. The CI service account may push images to one repository and discover the cluster. It receives deployment rights only in `releases`. Terraform restricts GitHub identity federation to main and the production environment. Forks must set `TF_VAR_github_repo` to their exact owner/repository first.

### Release

Protect the GitHub environment `production` and limit it to main. Set these **repository** Actions variables from Terraform outputs. Set GCP_PROJECT last to enable release jobs.

| Variable | Value |
| --- | --- |
| GCP_REGION | region |
| WIF_PROVIDER | identity_provider |
| DEPLOY_SA | delivery_account |
| GCP_PROJECT | Google project ID |

Push to main or dispatch **Verify and release**. A missing GCP_PROJECT leaves CI in verification mode. The release job publishes the exact tested image, deploys its digest and port-forwards the service for a commit check. No public load balancer is required.

```sh
kubectl -n releases get deployment,pods,hpa,pdb
kubectl -n releases port-forward service/release-monitor 8080:80
```

Readiness drops before shutdown. The rolling update keeps the existing replicas available. HPA targets 65% CPU between two and eight replicas. One replica must remain available during voluntary disruptions. Test rollback in a sandbox by making a revision fail readiness. The script restores the previous image on rollout or smoke test failure. The first deployment has no previous image. Manifest changes need an explicit revert. For manual recovery use `kubectl -n releases rollout undo deployment/release-monitor` and inspect `kubectl -n releases describe deploy release-monitor`.

Disable releases by removing GCP_PROJECT before running `terraform -chdir=infra destroy`. The example cluster has deletion protection disabled for teardown. This removes the entire lab, including its registry.
