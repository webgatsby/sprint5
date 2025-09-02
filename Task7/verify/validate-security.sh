#!/usr/bin/env bash
set -euo pipefail

echo "==> Quick validation of PodSecurity Admission & Gatekeeper"

echo "-- Namespace labels --"
kubectl get ns audit-zone -o=jsonpath='{.metadata.labels}' | jq .

echo "-- PSA dry-run on insecure manifests (should fail) --"
for f in insecure-manifests/*.yaml; do
  set +e
  kubectl apply --dry-run=server -f "$f" >/dev/null 2>&1
  rc=$?
  set -e
  echo "$f -> $([[ $rc -eq 0 ]] && echo PASS || echo REJECTED)"
done

echo "-- PSA+GK dry-run on secure manifests (should pass) --"
for f in secure-manifests/*.yaml; do
  kubectl apply --dry-run=server -f "$f" >/dev/null
  echo "$f -> PASS"
done

if kubectl get ns gatekeeper-system >/dev/null 2>&1; then
  echo "-- Gatekeeper objects --"
  kubectl get constrainttemplates.templates.gatekeeper.sh
  kubectl get k8sprivileged.constraints.gatekeeper.sh -A || true
  kubectl get k8shostpath.constraints.gatekeeper.sh -A || true
  kubectl get k8srunasnonroot.constraints.gatekeeper.sh -A || true
else
  echo "Gatekeeper not installed; skipping GK checks."
fi
