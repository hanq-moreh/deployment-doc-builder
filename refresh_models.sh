#!/usr/bin/env bash
# 사내망(VPN)에서 실행: cluster-status를 받아 models.json 을 갱신합니다.
#   bash refresh_models.sh && bash push.sh
# curl 은 브라우저가 아니라 CORS 제약이 없습니다. (단, cluster-status 에 네트워크로 닿아야 함)
set -e
cd "$(dirname "$0")"
URL="https://cluster-status.ce.moreh.dev/"

curl -fsSL "$URL" -o /tmp/cluster.html || { echo "❌ cluster-status 접속 실패 (VPN/네트워크 확인)"; exit 1; }

python3 - <<'PY'
import re, json, html
raw = open("/tmp/cluster.html", encoding="utf-8", errors="ignore").read()
text = html.unescape(re.sub(r"<[^>]+>", " ", raw))     # strip tags
pat = re.compile(r"(B300|H100|H200|L40S)\s+([a-z0-9][\w.\-]*)\s+GPUs[\s\S]{0,160}?Image\s+(vllm-openai:[^\s<,)]+)")
# 슬러그 → 정식 표시명 (필요하면 여기에 추가)
DISPLAY = {
  "kimi-k26":"Kimi K2.6", "glm51-fp8-b300":"GLM 5.1", "gpt-oss-120b":"GPT OSS 120B",
  "deepseek-v4-pro":"DeepSeek V4 Pro", "deepseek-v4-flash":"DeepSeek V4 Flash",
  "qwen36-27b":"Qwen 3.6 27B", "gemma4-31b":"Gemma 4 31B",
}
MM = {"Kimi K2.6":True, "GLM 5.1":True, "Qwen 3.6 27B":True, "Gemma 4 31B":True}
seen, out = set(), []
for hw, slug, img in pat.findall(text):
    if slug in seen: continue
    seen.add(slug)
    name = DISPLAY.get(slug, slug)
    out.append({"name":name, "hw":hw, "img":img, "mm":MM.get(name, False)})
json.dump(out, open("models.json","w",encoding="utf-8"), ensure_ascii=False, indent=2)
print(f"✅ models.json updated: {len(out)} models -> " + ", ".join(m['name'] for m in out))
PY

echo "이제 반영하려면:  bash push.sh"
