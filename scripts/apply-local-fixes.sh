#!/bin/bash
# Re-apply local (untracked) files that live outside the git projects.
set -euo pipefail
cd "$HOME/android" || exit 1

# Soong namespace root for the SM6225 CAF HALs.
# The per-HAL projects declare "imports: hardware/qcom-caf/sm6225", but the
# directory has no owner project in our manifests, so declare the namespace here.
if [ ! -f hardware/qcom-caf/sm6225/Android.bp ]; then
  cat > hardware/qcom-caf/sm6225/Android.bp <<'EOF'
soong_namespace {
    imports: [
        "vendor/qcom/opensource/commonsys-intf/display",
        "vendor/qcom/opensource/display",
    ],
}
EOF
  echo "created hardware/qcom-caf/sm6225/Android.bp"
fi
