# Kubernetes Microservices Deployment
A Helm lab with two independently deployed HTTP services, internal Services, health probes and CPU autoscaling. Catalogue and orders use the same Nginx sample response. They demonstrate deployment mechanics, not business APIs.

## Run
Use a local Kubernetes cluster with metrics-server installed.
```sh
helm lint .
helm template demo .
helm upgrade --install demo . --namespace microservices --create-namespace --wait --timeout 180s
kubectl -n microservices port-forward service/demo-catalogue 8080:80
```
Open http://localhost:8080. Inspect replicas with `kubectl -n microservices get deploy,hpa`.
Set `--set image=...` to roll out a new compatible image. Use `helm rollback demo 1 -n microservices --wait` to return to a previous revision.
Cleanup with `helm uninstall demo -n microservices`.
