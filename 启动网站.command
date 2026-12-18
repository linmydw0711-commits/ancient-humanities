#!/bin/bash
# 双击本文件即可启动网站（macOS）
# 网站启动后会自动打开浏览器：http://localhost:3100
cd "$(dirname "$0")" || exit 1

if lsof -ti tcp:3100 >/dev/null 2>&1; then
  echo "网站已经在运行，正在打开浏览器……"
  open http://localhost:3100
  echo "如果没有自动打开，请手动访问：http://localhost:3100"
  exit 0
fi

cd server || exit 1

if [ ! -d node_modules ]; then
  echo "首次启动，正在安装后端依赖（需要联网，只需一次）……"
  npm install || { echo "依赖安装失败，请检查网络后重试。"; read -n 1 -s -r -p "按任意键关闭窗口"; exit 1; }
fi

echo ""
echo "正在启动「古籍数字人文数据库」……"
echo "请保持本窗口开启；关闭窗口或按 Control + C 即停止网站。"
echo ""

(sleep 2 && open http://localhost:3100) &
npm start