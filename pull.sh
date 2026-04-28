#!/usr/bin/env bash
# pull.sh — 一键下载模型到 G 盘
# 用法: bash pull.sh <模型名>
# 示例: bash pull.sh llama2-uncensored:7b

set -e

MODEL_NAME="$1"
if [ -z "$MODEL_NAME" ]; then
    echo "❌ 用法: bash pull.sh <模型名>"
    echo "   示例: bash pull.sh llama2-uncensored:7b"
    echo ""
    echo "   可用模型列表见 models.csv"
    exit 1
fi

echo "📥 正在下载: $MODEL_NAME"
echo "   存储位置: G:\\Ollama\\Models"

# 通过 Windows PowerShell 调用 Ollama 拉取
powershell.exe -Command "
    \$env:OLLAMA_HOST='0.0.0.0'
    \$env:OLLAMA_MODELS='G:\Ollama\Models'
    ollama pull $MODEL_NAME
" 2>&1

if [ $? -eq 0 ]; then
    echo "✅ $MODEL_NAME 下载完成"
    echo "   存储: G:\\Ollama\\Models"
else
    echo "❌ 下载失败，请检查模型名是否正确"
    exit 1
fi
