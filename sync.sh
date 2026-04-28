#!/usr/bin/env bash
# sync.sh — 同步模型列表到 GitHub
# 自动扫描 G 盘当前模型，更新 models.csv 并推送到 GitHub

set -e

cd "$(dirname "$0")"

echo "🔍 正在扫描本地模型..."

# 获取当前模型列表
curl -s http://172.20.240.1:11434/api/tags --max-time 10 | python3 -c "
import json, sys
d = json.load(sys.stdin)
models = d.get('models', [])
print(f'name,provider,size_gb,status,source,notes')
for m in models:
    name = m['name']
    gb = round(m['size'] / 1e9, 1)
    print(f'{name},ollama,{gb},✅ 正常,Ollama官方,')
" > models.csv.tmp

# 保留已有备注
if [ -f models.csv ]; then
    python3 -c "
import csv
with open('models.csv') as f:
    old = {r['name']: r.get('notes','') for r in csv.DictReader(f)}
with open('models.csv.tmp') as f:
    rows = list(csv.DictReader(f))
with open('models.csv', 'w') as f:
    w = csv.DictWriter(f, fieldnames=['name','provider','size_gb','status','source','notes'])
    w.writeheader()
    for r in rows:
        r['notes'] = old.get(r['name'], '')
        w.writerow(r)
" 2>/dev/null
    rm models.csv.tmp
else
    mv models.csv.tmp models.csv
fi

echo "✅ 模型清单已更新"
echo "   共 $(tail -n +2 models.csv | wc -l) 个模型"

# 推送到 GitHub
git add models.csv
git commit -m "auto: sync model list $(date '+%Y-%m-%d %H:%M')" 2>/dev/null || true
git push 2>&1 | tail -1

echo "✅ 已同步到 GitHub"
