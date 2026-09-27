#!/bin/sh
# admission.sh down|up - take Kyverno's admission controller away, or bring it back. Bench only.
K="sh platform/k.sh"; D=deploy/kyverno-admission-controller
if [ "$1" = down ]; then
  $K -n kyverno scale $D --replicas=0
  $K -n kyverno wait --for=delete pod -l app.kubernetes.io/component=admission-controller --timeout=90s
  exit 0
fi
$K -n kyverno scale $D --replicas=1 && $K -n kyverno rollout status $D --timeout=120s
until $K get validatingwebhookconfigurations kyverno-resource-validating-webhook-cfg >/dev/null 2>&1; do sleep 1; done
echo "webhook registered: kyverno-resource-validating-webhook-cfg"
