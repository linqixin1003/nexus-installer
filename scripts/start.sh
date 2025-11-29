#!/bin/bash
################################################################################
# Nexus Repository Manager 启动脚本
# 用途: 启动 Nexus 服务
# 使用: ./start.sh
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
echo "  启动 Nexus Repository Manager"
echo "========================================="
echo ""

# 检查 Nexus 是否已安装
if [[ ! -d "${NEXUS_HOME}" ]]; then
    echo -e "${RED}错误: Nexus 未安装${NC}"
    echo "请先运行安装脚本: ./scripts/install.sh"
    exit 1
fi

# 检查是否已经在运行
if [[ -f "${NEXUS_DATA}/lock" ]] || pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo -e "${YELLOW}Nexus 已经在运行中${NC}"
    echo ""
    echo "如需重启，请先停止服务:"
    echo "  ./scripts/stop.sh"
    exit 0
fi

# 启动服务
echo "正在启动 Nexus..."
"${NEXUS_HOME}/bin/nexus" start

# 等待启动
echo ""
echo "等待服务启动..."
sleep 5

# 检查启动状态
if pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo -e "${GREEN}✓ Nexus 启动成功${NC}"
    echo ""
    echo "服务信息:"
    echo "  进程 ID: $(pgrep -f 'karaf.base.*nexus')"
    echo "  访问地址: http://localhost:8081"
    echo "  数据目录: ${NEXUS_DATA}"
    echo ""
    echo "查看日志:"
    echo "  tail -f ${NEXUS_DATA}/log/nexus.log"
    echo ""
    echo "检查状态:"
    echo "  ./scripts/status.sh"
    echo ""
    echo -e "${YELLOW}提示: 首次启动可能需要 1-2 分钟才能访问 Web UI${NC}"
else
    echo -e "${RED}✗ Nexus 启动失败${NC}"
    echo ""
    echo "请检查日志:"
    echo "  tail -100 ${NEXUS_DATA}/log/nexus.log"
    exit 1
fi
