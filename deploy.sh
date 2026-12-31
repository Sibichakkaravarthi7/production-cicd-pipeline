#!/usr/bin/env bash
set -euo pipefail
: "${IMAGE:?set immutable image}" "${GITHUB_SHA:?set expected commit}"
[[ $IMAGE =~ ^[a-z0-9.-]+/[a-zA-Z0-9/_-]+@sha256:[0-9a-f]{64}$ ]] || exit 2
k() { kubectl -n releases "$@"; }
prior=$(k get deployment release-monitor --ignore-not-found -o jsonpath='{.spec.template.spec.containers[0].image}')
rollback() {
  trap - ERR
  if [[ -n "$prior" && "$prior" != "$IMAGE" ]]; then
    echo "Restoring previous image $prior" >&2
    k set image deployment/release-monitor "web=$prior"
    k rollout status deployment/release-monitor --timeout=8m
  fi
  exit 1
}
trap rollback ERR
sed "s|IMAGE_REF|$IMAGE|g" k8s/workload.yaml | k apply -f -
k rollout status deployment/release-monitor --timeout=8m
k port-forward service/release-monitor 18080:80 &
forward=$!
trap 'kill "$forward" 2>/dev/null || true' EXIT
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 --max-time 5 http://127.0.0.1:18080/api/release |
  jq -e --arg sha "$GITHUB_SHA" '.ready and .revision == $sha'
