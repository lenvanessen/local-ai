import json, os, subprocess, sys, urllib.request, urllib.parse
r = sys.argv[1]
d = os.path.expanduser("~/.omlx/models/" + r)
info = json.load(urllib.request.urlopen(f"https://huggingface.co/api/models/{r}?blobs=true"))
bad = []
for f in info["siblings"]:
    n = f["rfilename"]
    out = os.path.normpath(os.path.join(d, n))
    assert out.startswith(d + os.sep), n
    os.makedirs(os.path.dirname(out), exist_ok=True)
    if not (os.path.exists(out) and os.path.getsize(out) == f["size"]):
        subprocess.run(["curl", "-sSfL", "--retry", "5", "-C", "-", "-o", out,
                        f"https://huggingface.co/{r}/resolve/{info['sha']}/{urllib.parse.quote(n)}"], check=True)
    if os.path.getsize(out) != f["size"]:
        bad.append(n)
    print(n, flush=True)
print("size mismatch:" if bad else "all files complete", *bad)
