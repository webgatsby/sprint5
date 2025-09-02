#!/usr/bin/env bash
set -euo pipefail

echo "==> Creating namespace with Pod Security 'restricted' labels"
kubectl apply -f 01-create-namespace.yaml >/dev/null

echo "==> Verifying labels on namespace 'audit-zone'"
kubectl get ns audit-zone -o json | jq -r '.metadata.labels' | grep -E 'pod-security.kubernetes.io/enforce.*restricted' >/dev/null || {
  echo "Namespace 'audit-zone' does not have enforce=restricted label"; exit 1;
}

echo "==> (Dry-run) Applying insecure manifests; these SHOULD be rejected"
FAILED=0
for f in insecure-manifests/*.yaml; do
  set +e
  kubectl apply --dry-run=server -f "$f" >/tmp/out.txt 2>&1
  rc=$?
  set -e
  if [[ $rc -eq 0 ]]; then
    echo "ERROR: $f unexpectedly passed server-side validation"
    FAILED=1
  else
    echo "OK: $f was correctly rejected"
  fi
done

if [[ $FAILED -ne 0 ]]; then
  echo "One or more insecure manifests were not rejected as expected"; exit 1
fi

echo "==> (Dry-run) Applying secure manifests; these SHOULD pass"
for f in secure-manifests/*.yaml; do
  kubectl apply --dry-run=server -f "$f" >/dev/null
  echo "OK: $f passed validation"
done

echo "==> Checking Gatekeeper constraints (if Gatekeeper is installed)"
if kubectl get ns gatekeeper-system >/dev/null 2>&1; then
  echo "Gatekeeper seems installed. Checking constraints..."

  kubectl apply -f gatekeeper/constraint-templates/ >/dev/null
  kubectl apply -f gatekeeper/constraints/ >/dev/null

  echo "-- Testing Gatekeeper by attempting to apply insecure manifests again (dry-run server) --"
  FAILED=0
  for f in insecure-manifests/*.yaml; do
    set +e
    kubectl apply --dry-run=server -f "$f" >/tmp/out.txt 2>&1
    rc=$?
    set -e
    if [[ $rc -eq 0 ]]; then
      echo "ERROR: $f unexpectedly passed with Gatekeeper"
      FAILED=1
    else
      echo "OK (GK): $f rejected as expected"
    fi
  done
  [[ $FAILED -eq 0 ]] || { echo "Gatekeeper did not reject all insecure manifests"; exit 1; }
else
  cat <<'NOTE'
NOTE: Gatekeeper does not appear to be installed (namespace gatekeeper-system not found).
      Install Gatekeeper first, e.g.:
        kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml
      Then re-run this script.
NOTE
fi

echo "==> All checks passed."
