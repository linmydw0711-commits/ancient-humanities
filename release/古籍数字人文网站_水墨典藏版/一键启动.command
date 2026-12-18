#!/bin/bash
# 双击本文件即可启动本目录中的独立保存版网站
# 启动后自动打开：http://localhost:3100
cd "$(dirname "$0")" || exit 1

if lsof -ti tcp:3100 >/dev/null 2>&1; then
  echo "3100 端口已有网站在运行，正在打开浏览器……"
  open http://localhost:3100
  exit 0
fi

cd server || exit 1

if [ ! -d node_modules ]; then
  echo "首次启动，正在安装后端依赖（需要联网，只需一次）……"
  npm install || { echo "依赖安装失败，请检查网络后重试。"; read -n 1 -s -r -p "按任意键关闭窗口"; exit 1; }
fi

if [ ! -f .env ]; then
  echo "未找到 server/.env，请先按《启动说明.md》配置数据库连接。"
  read -n 1 -s -r -p "按任意键关闭窗口"
  exit 1
fi

echo ""
echo "正在启动「古籍数字人文数据库 · 水墨典藏版」……"
echo "请保持本窗口开启；关闭窗口或按 Control + C 即停止网站。"
echo ""

(sleep 2 && open http://localhost:3100) &
npm start