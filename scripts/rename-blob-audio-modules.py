import re, glob

src_names = set()
for f in glob.glob("hardware/qcom-caf/sm6225/audio/**/Android.bp", recursive=True):
    s = open(f, encoding="utf-8", errors="replace").read()
    src_names.update(re.findall(r'name:\s*"([^"]+)"', s))

p = "vendor/xiaomi/topaz/Android.bp"
s = open(p, encoding="utf-8").read()
blob_names = re.findall(r'name:\s*"([^"]+)"', s)
dup = sorted(n for n in blob_names if n in src_names)
print("duplicates:", len(dup))
for n in dup:
    print("  ", n)

renamed = 0
for n in dup:
    if s.count('name: "%s"' % n) == 1:
        s = s.replace('name: "%s"' % n, 'name: "%s-blob"' % n, 1)
        renamed += 1
open(p, "w").write(s)
print("renamed:", renamed)
