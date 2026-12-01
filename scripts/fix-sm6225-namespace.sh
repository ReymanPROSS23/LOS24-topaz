#!/bin/bash
# 1) The sm8250 display tree must leave the build entirely: renaming the folder keeps its
#    Android.bp inside the same Soong namespace and still conflicts with sm6225 display.
# 2) The sm6225 namespace must only provide DISPLAY modules; its audio/dataipa trees are
#    unused (audio HAL comes from sm8250) and define duplicate module names.
set -euo pipefail
cd "$HOME/android" || exit 1

# 1) drop the sm8250 display tree (restorable with `repo sync`)
if [ -d hardware/qcom-caf/sm8250/display.disabled ]; then
  rm -rf hardware/qcom-caf/sm8250/display.disabled
  echo "removed sm8250/display.disabled"
fi
if [ -d hardware/qcom-caf/sm8250/display ]; then
  rm -rf hardware/qcom-caf/sm8250/display
  echo "removed sm8250/display"
fi

# 2) disable non-display module definitions in the sm6225 tree
n=0
while IFS= read -r bp; do
  mv "$bp" "$bp.disabled"
  n=$((n+1))
done < <(find hardware/qcom-caf/sm6225/audio hardware/qcom-caf/sm6225/dataipa \
             hardware/qcom-caf/sm6225/data-ipa-cfg-mgr \
             -name Android.bp 2>/dev/null)
echo "disabled $n Android.bp files in sm6225 audio/dataipa trees"

echo "== remaining sm6225 modules =="
find hardware/qcom-caf/sm6225 -name Android.bp | head -10
