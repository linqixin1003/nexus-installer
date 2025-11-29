#!/bin/bash
################################################################################
# Nexus Repository Manager 状态检查脚本
# 用途: 检查 Nexus 服务状态
# 使用: ./status.sh
################################################################################

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置变量
NEXUS_HOME="/opt/nexus/nexus"
NEXUS_DATA="/var/nexus-data"
NEXUS_URL="http://localhost:8081"

echo "========================================="
echo "  Nexus Repository Manager 状态"
echo "========================================="
echo ""

# 检查安装状态
echo -n "安装状态: "
if [[ -d "${NEXUS_HOME}" ]]; then
    echo -e "${GREEN}✓ 已安装${NC}"
    if [[ -L "/opt/nexus/nexus" ]]; then
        NEXUS_VERSION=$(readlink /opt/nexus/nexus | sed 's/nexus-//')
        echo "  版本: ${NEXUS_VERSION}"
    fi
    echo "  安装目录: ${NEXUS_HOME}"
else
    echo -e "${RED}✗ 未安装${NC}"
    exit 1
fi

# 检查进程状态
echo ""
echo -n "进程状态: "
if pgrep -f "karaf.base.*nexus" > /dev/null; then
    PID=$(pgrep -f "karaf.base.*nexus")
    echo -e "${GREEN}✓ 运行中${NC}"
    echo "  进程 ID: ${PID}"
    
    # 显示内存使用
    if command -v ps &> /dev/null; then
        MEM=$(ps -p $PID -o rss= | awk '{print int($1/1024)"MB"}')
        echo "  内存使用: ${MEM}"
    fi
    
    # 显示运行时间
    if command -v ps &> /dev/null; then
        UPTIME=$(ps -p $PID -o etime= | xargs)
        echo "  运行时间: ${UPTIME}"
    fi
else
    echo -e "${RED}✗ 未运行${NC}"
fi

# 检查数据目录
echo ""
echo -n "数据目录: "
if [[ -d "${NEXUS_DATA}" ]]; then
    echo -e "${GREEN}✓ 存在${NC}"
    echo "  路径: ${NEXUS_DATA}"
    
    # 显示磁盘使用
    if command -v du &> /dev/null; then
        SIZE=$(du -sh "${NEXUS_DATA}" 2>/dev/null | cut -f1)
        echo "  大小: ${SIZE}"
    fi
    
    # 检查初始密码文件
    if [[ -f "${NEXUS_DATA}/admin.password" ]]; then
        echo -e "  ${YELLOW}! 检测到初始密码文件，请尽快修改密码${NC}"
    fi
else
    echo -e "${YELLOW}! 不存在${NC}"
fi

# 检查网络服务
echo ""
echo -n "Web 服务: "
if curl -s --connect-timeout 5 "${NEXUS_URL}" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ 可访问${NC}"
    echo "  URL: ${NEXUS_URL}"
else
    if pgrep -f "karaf.base.*nexus" > /dev/null; then
        echo -e "${YELLOW}! 进程运行但服务未就绪（可能仍在启动）${NC}"
    else
        echo -e "${RED}✗ 不可访问${NC}"
    fi
fi

# 检查端口
echo ""
echo -n "端口 8081: "
if lsof -Pi :8081 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${GREEN}✓ 监听中${NC}"
else
    echo -e "${RED}✗ 未监听${NC}"
fi

# 检查日志文件
echo ""
echo "日志文件:"
if [[ -f "${NEXUS_DATA}/log/nexus.log" ]]; then
    echo -e "  ${GREEN}✓${NC} nexus.log"
    LOG_SIZE=$(du -h "${NEXUS_DATA}/log/nexus.log" 2>/dev/null | cut -f1)
    echo "    大小: ${LOG_SIZE}"
    
    # 显示最后几行日志
    echo "    最后更新:"
    tail -3 "${NEXUS_DATA}/log/nexus.log" 2>/dev/null | sed 's/^/      /'
else
    echo -e "  ${YELLOW}!${NC} 日志文件不存在"
fi

# 检查磁盘空间
echo ""
echo "系统资源:"
if command -v df &> /dev/null; then
    FREE_SPACE=$(df -h "${NEXUS_DATA}" | tail -1 | awk '{print $4}')
    USAGE=$(df -h "${NEXUS_DATA}" | tail -1 | awk '{print $5}')
    echo "  磁盘空间: ${FREE_SPACE} 可用 (已使用 ${USAGE})"
fi

# 快速操作提示
echo ""
echo "========================================="
echo "  快速操作"
echo "========================================="
if pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo "停止服务: ./scripts/stop.sh"
    echo "重启服务: ./scripts/stop.sh && ./scripts/start.sh"
    echo "查看日志: tail -f ${NEXUS_DATA}/log/nexus.log"
    echo "访问界面: open ${NEXUS_URL}"
else
    echo "启动服务: ./scripts/start.sh"
    echo "查看日志: tail -f ${NEXUS_DATA}/log/nexus.log"
fi
echo ""
