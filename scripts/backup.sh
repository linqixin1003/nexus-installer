#!/bin/bash
################################################################################
# Nexus Repository Manager 备份脚本
# 用途: 备份 Nexus 数据目录
# 使用: ./backup.sh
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
BACKUP_DIR="/Users/conalin/Documents/game/Maven/backup"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="nexus-backup-${DATE}.tar.gz"

echo "========================================="
echo "  Nexus Repository Manager 备份工具"
echo "========================================="
echo ""

# 检查备份目录
if [[ ! -d "${BACKUP_DIR}" ]]; then
    echo "创建备份目录: ${BACKUP_DIR}"
    mkdir -p "${BACKUP_DIR}"
fi

# 检查 Nexus 是否安装
if [[ ! -d "${NEXUS_DATA}" ]]; then
    echo -e "${RED}错误: Nexus 数据目录不存在${NC}"
    exit 1
fi

# 检查是否需要停止服务
if pgrep -f "karaf.base.*nexus" > /dev/null; then
    echo -e "${YELLOW}警告: Nexus 正在运行${NC}"
    read -p "是否停止服务以确保数据一致性? (推荐) (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "停止 Nexus 服务..."
        "${NEXUS_HOME}/bin/nexus" stop
        
        # 等待停止
        echo "等待服务完全停止..."
        while pgrep -f "karaf.base.*nexus" > /dev/null; do
            sleep 2
            echo -n "."
        done
        echo ""
        echo -e "${GREEN}✓ 服务已停止${NC}"
        RESTART_AFTER=true
    else
        echo -e "${YELLOW}注意: 在线备份可能导致数据不一致${NC}"
        RESTART_AFTER=false
    fi
else
    RESTART_AFTER=false
fi

# 执行备份
echo ""
echo "开始备份..."
echo "  源目录: ${NEXUS_DATA}"
echo "  目标文件: ${BACKUP_DIR}/${BACKUP_FILE}"
echo ""

# 创建备份
tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" \
    --exclude="${NEXUS_DATA}/tmp/*" \
    --exclude="${NEXUS_DATA}/log/*.log" \
    -C "$(dirname ${NEXUS_DATA})" \
    "$(basename ${NEXUS_DATA})"

# 检查备份结果
if [[ $? -eq 0 ]]; then
    BACKUP_SIZE=$(du -h "${BACKUP_DIR}/${BACKUP_FILE}" | cut -f1)
    echo -e "${GREEN}✓ 备份成功${NC}"
    echo ""
    echo "备份信息:"
    echo "  文件名: ${BACKUP_FILE}"
    echo "  大小: ${BACKUP_SIZE}"
    echo "  路径: ${BACKUP_DIR}/${BACKUP_FILE}"
else
    echo -e "${RED}✗ 备份失败${NC}"
    exit 1
fi

# 重启服务（如果之前停止了）
if [[ "${RESTART_AFTER}" == "true" ]]; then
    echo ""
    echo "重启 Nexus 服务..."
    "${NEXUS_HOME}/bin/nexus" start
    echo -e "${GREEN}✓ 服务已启动${NC}"
fi

# 清理旧备份
echo ""
read -p "是否清理超过 7 天的旧备份? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    DELETED=$(find "${BACKUP_DIR}" -name "nexus-backup-*.tar.gz" -mtime +7 -delete -print | wc -l)
    if [[ $DELETED -gt 0 ]]; then
        echo -e "${GREEN}✓ 已删除 ${DELETED} 个旧备份文件${NC}"
    else
        echo "没有需要清理的旧备份"
    fi
fi

# 列出所有备份
echo ""
echo "现有备份文件:"
ls -lh "${BACKUP_DIR}"/nexus-backup-*.tar.gz 2>/dev/null | awk '{print "  " $9 " (" $5 ")"}'|| echo "  无备份文件"

echo ""
echo -e "${GREEN}备份完成！${NC}"
