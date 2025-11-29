#!/bin/bash
################################################################################
# Nexus Repository Manager 停止脚本
# 用途: 停止 Nexus 服务
# 使用: ./stop.sh
################################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置变量
NEXUS_HOME="/opt/nexus/nexus"
NEXUS_DATA="/var/nexus-data"

echo "========================================="
echo "  停止 Nexus Repository Manager"
echo "========================================="
echo ""

# 检查 Nexus 是否已安装
if [[ ! -d "${NEXUS_HOME}" ]]; then
    echo -e "${RED}错误: Nexus 未安装${NC}"
    exit 1
fi

# 检查是否正在运行
if ! pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo -e "${YELLOW}Nexus 未在运行${NC}"
    exit 0
fi

# 停止服务
echo "正在停止 Nexus..."
"${NEXUS_HOME}/bin/nexus" stop

# 等待停止
echo "等待服务完全停止..."
TIMEOUT=60
ELAPSED=0

while pgrep -f "karaf.base.*nexus" > /dev/null; do
    if [[ $ELAPSED -ge $TIMEOUT ]]; then
        echo -e "${RED}✗ 停止超时，强制终止进程${NC}"
        pkill -9 -f "karaf.base.*nexus"
        break
    fi
    sleep 2
    ELAPSED=$((ELAPSED + 2))
    echo -n "."
done

echo ""

# 验证停止状态
if ! pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo -e "${GREEN}✓ Nexus 已成功停止${NC}"
    
    # 清理锁文件（如果存在）
    if [[ -f "${NEXUS_DATA}/lock" ]]; then
        rm -f "${NEXUS_DATA}/lock"
    fi
else
    echo -e "${RED}✗ Nexus 停止失败${NC}"
    exit 1
fi
