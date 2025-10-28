#!/bin/bash

# 使用方法: ./add-icon.sh <你的图标文件.png>

if [ -z "$1" ]; then
    echo "用法: ./add-icon.sh <图标文件路径>"
    echo "例如: ./add-icon.sh ~/Downloads/icon.png"
    exit 1
fi

ICON_FILE="$1"
ASSETS_DIR="LGtools/Assets.xcassets/AppIcon.appiconset"

# 检查文件是否存在
if [ ! -f "$ICON_FILE" ]; then
    echo "错误: 文件不存在: $ICON_FILE"
    exit 1
fi

echo "正在生成不同尺寸的图标..."

# 使用 sips 命令生成不同尺寸
# iOS 需要的尺寸
sips -z 1024 1024 "$ICON_FILE" --out "$ASSETS_DIR/icon-1024.png" 2>/dev/null

echo "✅ 图标已生成到: $ASSETS_DIR"
echo ""
echo "下一步:"
echo "1. 在 Xcode 中打开项目"
echo "2. 选择 Assets.xcassets > AppIcon"
echo "3. 将生成的 icon-1024.png 拖入 1024x1024 的位置"
echo ""
echo "或者直接替换现有图标:"
echo "打开 Finder: $ASSETS_DIR"
