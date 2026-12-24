"""Speed test for oMLX. Usage: python3 ai-speedtest.py"""
import json, os, time, urllib.request
from concurrent.futures import ThreadPoolExecutor

s = json.load(open(os.path.expanduser("~/.omlx/settings.json")))
KEY = next(k["key"] for k in s["auth"]["sub_keys"] if k["name"] == "collega")
PROMPTS = {
    "translategemma-27b-it-8bit": "Translate into English:\n" + "\n".join(
        f"{n}. Bestelling {1000+n} met {n} dozen wordt op {n % 28 + 1} januari geleverd; u ontvangt vooraf een e-mail." for n in range(1, 26)),
    "Qwen4-35B-A3B-oQ6e-mtp": "Write a detailed explanation, with Python examples, of how to debug a memory leak.",
}

def run(model, i=0):
    body = {"model": model, "max_tokens": 600, "stream": True, "stream_options": {"include_usage": True},
            "messages": [{"role": "user", "content": f"[run {i} {time.time()}] {PROMPTS[model]}"}]}
    req = urllib.request.Request("http://127.0.0.1:8000/v1/chat/completions", data=json.dumps(body).encode(),
                                 headers={"Authorization": "Bearer " + KEY, "Content-Type": "application/json"})
    start = time.time(); first = None; tokens = 0
    with urllib.request.urlopen(req, timeout=600) as r:
        for line in r:
            if not line.startswith(b"data: ") or line.startswith(b"data: [DONE]"):
                continue
            d = json.loads(line[6:])
            if d.get("usage"):
                tokens = d["usage"]["completion_tokens"]
            delta = (d.get("choices") or [{}])[0].get("delta", {})
            if first is None and (delta.get("content") or delta.get("reasoning_content")):
                first = time.time()
    return start, first, time.time(), tokens

for model in PROMPTS:
    run(model)  # warm-up, loads the model
    st, first, end, n = run(model, 1)
    print(f"{model}\n  1 request : first token {first-st:.1f}s, {n/(end-first):.0f} tokens/s ({n} tokens)")
    t = time.time()
    with ThreadPoolExecutor(4) as ex:
        res = list(ex.map(lambda i: run(model, i), range(2, 6)))
    print(f"  4 requests: {sum(r[3] for r in res)/(time.time()-t):.0f} tokens/s total (includes prompt processing)")
