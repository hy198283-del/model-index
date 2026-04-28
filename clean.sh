#!/usr/bin/env bash
# clean.sh — 清理跑不动的模型，释放 G 盘空间
# 用法: bash clean.sh <模型名>
# 示例: bash clean.sh gemma4:e2b

set -e

MODEL_NAME="$1"
if [ -z "$MODEL_NAME" ]; then
    echo "❌ 用法: bash clean.sh <模型名>"
    echo "   示例: bash clean.sh gemma4:e2b"
    echo ""
    echo "   当前模型列表见 models.csv"
    echo "   先用: ollama list 查看所有模型"
    exit 1
fi

echo "🗑️  正在删除: $MODEL_NAME"

# 通过 API 删除
curl -s -X DELETE "http://172.20.240.1:11434/api/delete" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$MODEL_NAME\"}" --max-time 10

if [ $? -eq 0 ]; then
    echo "✅ $MODEL_NAME 已删除"
    echo "   建议同步更新 models.csv"
else
    echo "❌ 删除失败"
fi
