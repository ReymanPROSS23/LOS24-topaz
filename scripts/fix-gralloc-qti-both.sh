#!/bin/bash
# Both namespaces need a libgralloc.qti module: the vendor blob namespace imports
# hardware/qcom-caf/sm6225, while other display trees use vendor/qcom/opensource/display.
# Keep both modules, but only the bengal (sm6225) one is installed - the other one is marked
# installable:false so the packaging step stays unique.
set -euo pipefail
cd "$HOME/android" || exit 1

git -C hardware/qcom-caf/sm6225/display checkout HEAD -- gralloc/Android.bp
echo "restored sm6225 gralloc/Android.bp"

python3 - <<'PY'
import re
p = "vendor/qcom/opensource/display/gralloc/Android.bp"
s = open(p).read()
if "installable: false" in s:
    print("already non-installable")
else:
    s2 = re.sub(r'^(cc_library_shared\s*\{\s*\n\s*name: "libgralloc\.qti",\s*\n)',
                r'\1    installable: false,\n', s, count=1, flags=re.M)
    if s2 == s:
        raise SystemExit("pattern not found")
    open(p, "w").write(s2)
    print("marked vendor/qcom/opensource/display libgralloc.qti non-installable")
PY
grep -n -A3 'name: "libgralloc.qti"' vendor/qcom/opensource/display/gralloc/Android.bp | head -6
