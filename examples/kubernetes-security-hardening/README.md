# Kubernetes Security Hardening
A namespace-scoped lab combining Kubernetes restricted Pod Security Admission, a read-only deployment role and default-deny network policies with DNS egress.

## Run
Use a disposable cluster with a NetworkPolicy-capable CNI such as Calico or Cilium.
```sh
kubectl apply --dry-run=server -f policies.yaml
kubectl apply -f policies.yaml
kubectl auth can-i list deployments -n hardened --as=system:serviceaccount:hardened:reader
kubectl auth can-i delete deployments -n hardened --as=system:serviceaccount:hardened:reader
```
Expect yes then no. Impersonation checks require an administrator account.
A privileged pod in this namespace must be rejected by admission. NetworkPolicy enforcement depends on the cluster CNI. This lab does not claim CIS certification or a completed audit.
Cleanup only this lab with `kubectl delete namespace hardened`.
