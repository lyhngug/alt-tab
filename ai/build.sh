#!/bin/bash

python3 scripts/assets/compile_illustrations.py --check || exit $?

# 自动从 changelog.md 检测版本号（代码中定义的最新版本）
VERSION=$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' changelog.md | head -1)
if [ -n "$VERSION" ]; then
  echo "📦 检测到版本号: $VERSION (from changelog.md)"
  export CURRENT_PROJECT_VERSION=$VERSION
else
  # 如果 changelog.md 中没有，尝试从 git tag 获取
  VERSION=$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//')
  if [ -n "$VERSION" ]; then
    echo "📦 检测到版本号: $VERSION (from git tag)"
    export CURRENT_PROJECT_VERSION=$VERSION
  else
    echo "⚠️  未找到版本号，使用默认版本号"
  fi
fi
xcodebuild \
  -project alt-tab-macos.xcodeproj \
  -scheme Debug \
  -configuration Debug \
  -derivedDataPath DerivedData \
  CURRENT_PROJECT_VERSION=$VERSION
