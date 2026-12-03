#!/usr/bin/env bash
set -Eeuo pipefail

NAMESPACE=mediclaim
BASE_URL=https://mediclaim-portal.duckdns.org
REGISTRY=us-central1-docker.pkg.dev/mediclaim-509016/healthcare-claims

get_image() {
  kubectl get deployment "mediclaim-$1" \
    -n "$NAMESPACE" \
    -o "jsonpath={.spec.template.spec.containers[?(@.name==\"$1\")].image}"
}

check_health() {
  curl --fail --silent --show-error --max-time 15 \
    "$BASE_URL/" > /dev/null &&
  curl --fail --silent --show-error --max-time 15 \
    "$BASE_URL/api/health" |
    jq -e '.api == "running" and .database == "connected"' > /dev/null
}

backend_version() {
  curl --fail --silent --show-error --max-time 15 \
    -H 'Cache-Control: no-cache' \
    "$BASE_URL/api/version?t=$(date +%s%N)" |
    jq -er '.version'
}

frontend_version() {
  curl --fail --silent --show-error --max-time 15 \
    -H 'Cache-Control: no-cache' \
    "$BASE_URL/version.txt?t=$(date +%s%N)"
}

wait_for_rollout() {
  kubectl rollout status deployment/"mediclaim-$1" \
    -n "$NAMESPACE" --timeout=300s
}

verify_public() {
  local expected_backend="$1"
  local expected_frontend="$2"
  local consecutive=0

  for attempt in $(seq 1 30); do
    if check_health; then
      actual_backend=$(backend_version 2>/dev/null || true)
      actual_frontend=$(frontend_version 2>/dev/null || true)

      if [[ -z "$expected_backend" ||
            "$actual_backend" == "$expected_backend" ]] &&
         [[ -z "$expected_frontend" ||
            "$actual_frontend" == "$expected_frontend" ]]; then

        consecutive=$((consecutive + 1))

        if [[ "$consecutive" -ge 3 ]]; then
          echo "Public application health: PASSED"
          echo "Backend SHA: ${expected_backend:-not available on legacy image}"
          echo "Frontend SHA: ${expected_frontend:-not available on legacy image}"
          return 0
        fi
      else
        consecutive=0
      fi
    else
      consecutive=0
    fi

    sleep 5
  done

  echo "Public verification failed."
  return 1
}

OLD_BACKEND=$(get_image backend)
OLD_FRONTEND=$(get_image frontend)

[[ -n "$OLD_BACKEND" && -n "$OLD_FRONTEND" ]]

check_health

OLD_BACKEND_SHA=$(backend_version 2>/dev/null || true)
OLD_FRONTEND_SHA=$(frontend_version 2>/dev/null || true)

if [[ ! "$OLD_BACKEND_SHA" =~ ^[0-9a-f]{40}$ ]]; then
  OLD_BACKEND_SHA=""
fi

if [[ ! "$OLD_FRONTEND_SHA" =~ ^[0-9a-f]{40}$ ]]; then
  OLD_FRONTEND_SHA=""
fi

if [[ -n "$OLD_BACKEND_SHA" &&
      "${OLD_BACKEND##*:}" != "$OLD_BACKEND_SHA" ]]; then
  echo "Previous backend version mismatch."
  exit 1
fi

if [[ -n "$OLD_FRONTEND_SHA" &&
      "${OLD_FRONTEND##*:}" != "$OLD_FRONTEND_SHA" ]]; then
  echo "Previous frontend version mismatch."
  exit 1
fi

if [[ "${TEST_ROLLBACK:-false}" == "true" ]]; then
  if [[ -z "$OLD_BACKEND_SHA" || -z "$OLD_FRONTEND_SHA" ]]; then
    echo "Complete a successful version-aware deployment first."
    exit 1
  fi
fi

echo "Previous backend image: $OLD_BACKEND"
echo "Previous frontend image: $OLD_FRONTEND"

NEW_BACKEND="$REGISTRY/backend:$GITHUB_SHA"
NEW_FRONTEND="$REGISTRY/frontend:$GITHUB_SHA"

changed=false

rollback() {
  local result=$?
  trap - EXIT

  if [[ "$result" -ne 0 && "$changed" == "true" ]]; then
    echo "::warning::Deployment failed. Starting rollback."

    set +e

    rollback_failed=0

    kubectl set image deployment/mediclaim-backend \
      "backend=$OLD_BACKEND" -n "$NAMESPACE" ||
      rollback_failed=1

    kubectl set image deployment/mediclaim-frontend \
      "frontend=$OLD_FRONTEND" -n "$NAMESPACE" ||
      rollback_failed=1

    wait_for_rollout backend || rollback_failed=1
    wait_for_rollout frontend || rollback_failed=1

    [[ "$(get_image backend)" == "$OLD_BACKEND" ]] ||
      rollback_failed=1

    [[ "$(get_image frontend)" == "$OLD_FRONTEND" ]] ||
      rollback_failed=1

    verify_public "$OLD_BACKEND_SHA" "$OLD_FRONTEND_SHA" ||
      rollback_failed=1

    if [[ "$rollback_failed" == "0" ]]; then
      echo "ROLLBACK VERIFIED: Previous images restored."
    else
      echo "::error::Rollback verification failed."
    fi
  fi

  exit "$result"
}

trap rollback EXIT

changed=true

kubectl set image deployment/mediclaim-backend \
  "backend=$NEW_BACKEND" -n "$NAMESPACE"

wait_for_rollout backend

if [[ "${TEST_ROLLBACK:-false}" == "true" ]]; then
  echo "::warning::Injecting nonexistent frontend image."
  NEW_FRONTEND="$REGISTRY/frontend:rollback-nonexistent-${GITHUB_RUN_ID}"
fi

kubectl set image deployment/mediclaim-frontend \
  "frontend=$NEW_FRONTEND" -n "$NAMESPACE"

wait_for_rollout frontend

verify_public "$GITHUB_SHA" "$GITHUB_SHA"

echo "DEPLOYMENT VERIFIED: Both application components serve $GITHUB_SHA"

changed=false
