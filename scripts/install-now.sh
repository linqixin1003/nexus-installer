#!/bin/bash
################################################################################
# Nexus Repository Manager 快速安装脚本
# 用途: 跳过环境检查，直接安装
################################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置变量
NEXUS_VERSION="${1:-3.62.0-01}"
NEXUS_HOME="/opt/nexus"
NEXUS_DATA="/var/nexus-data"
DOWNLOAD_URL="https://download.sonatype.com/nexus/3/nexus-${NEXUS_VERSION}-unix.tar.gz"
TEMP_DIR="/tmp/nexus-install"

echo "========================================="
echo "  Nexus Repository Manager 快速安装"
echo "  版本: ${NEXUS_VERSION}"
echo "========================================="
echo ""

# 步骤 1: 创建目录
echo -e "${BLUE}[1/7]${NC} 创建安装目录..."
sudo mkdir -p "${NEXUS_HOME}"
sudo mkdir -p "${NEXUS_DATA}"
sudo chown $(whoami) "${NEXUS_HOME}"
sudo chown $(whoami) "${NEXUS_DATA}"
echo -e "${GREEN}✓${NC} 目录创建完成"
echo ""

# 步骤 2: 下载 Nexus
echo -e "${BLUE}[2/7]${NC} 下载 Nexus ${NEXUS_VERSION}..."
mkdir -p "${TEMP_DIR}"
cd "${TEMP_DIR}"

if [[ -f "nexus-${NEXUS_VERSION}-unix.tar.gz" ]]; then
    echo -e "${YELLOW}安装包已存在，跳过下载${NC}"
else
    echo "下载地址: ${DOWNLOAD_URL}"
    if command -v curl &> /dev/null; then
        curl -L -o "nexus-${NEXUS_VERSION}-unix.tar.gz" "${DOWNLOAD_URL}"
    else
        echo -e "${RED}错误: 需要 curl 命令${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓${NC} 下载完成"
fi
echo ""

# 步骤 3: 解压安装
echo -e "${BLUE}[3/7]${NC} 解压并安装..."
tar -xzf "nexus-${NEXUS_VERSION}-unix.tar.gz" -C "${NEXUS_HOME}"

# 创建符号链接
cd "${NEXUS_HOME}"
if [[ -L "nexus" ]]; then
    rm nexus
fi
ln -s "nexus-${NEXUS_VERSION}" nexus
echo -e "${GREEN}✓${NC} 解压完成"
echo ""

# 步骤 4: 配置 Nexus
echo -e "${BLUE}[4/7]${NC} 配置 Nexus..."

# 配置数据目录
cat > "${NEXUS_HOME}/nexus/bin/nexus.vmoptions" << EOF
-Xms2G
-Xmx2G
-XX:MaxDirectMemorySize=2G
-XX:+UnlockDiagnosticVMOptions
-XX:+LogVMOutput
-XX:LogFile=${NEXUS_DATA}/log/jvm.log
-XX:-OmitStackTraceInFastThrow
-Djava.net.preferIPv4Stack=true
-Dkaraf.home=.
-Dkaraf.base=.
-Dkaraf.etc=etc/karaf
-Djava.util.logging.config.file=etc/karaf/java.util.logging.properties
-Dkaraf.data=${NEXUS_DATA}
-Dkaraf.log=${NEXUS_DATA}/log
-Djava.io.tmpdir=${NEXUS_DATA}/tmp
EOF

# 设置执行权限
chmod +x "${NEXUS_HOME}/nexus/bin/nexus"
echo -e "${GREEN}✓${NC} 配置完成"
echo ""

# 步骤 5: 保存配置副本
echo -e "${BLUE}[5/7]${NC} 保存配置文件..."
PROJECT_DIR="/Users/conalin/Documents/game/Maven"
mkdir -p "${PROJECT_DIR}/config"
cp "${NEXUS_HOME}/nexus/bin/nexus.vmoptions" "${PROJECT_DIR}/config/" 2>/dev/null || true
echo -e "${GREEN}✓${NC} 配置已保存"
echo ""

# 步骤 6: 设置权限
echo -e "${BLUE}[6/7]${NC} 设置文件权限..."
chmod -R 755 "${NEXUS_HOME}/nexus"
chmod -R 755 "${NEXUS_DATA}"
echo -e "${GREEN}✓${NC} 权限设置完成"
echo ""

# 步骤 7: 清理
echo -e "${BLUE}[7/7]${NC} 完成安装..."
cd ~
echo -e "${GREEN}✓${NC} 安装完成"
echo ""

# 打印信息
echo "========================================="
echo "  安装成功！"
echo "========================================="
echo ""
echo "安装信息:"
echo "  版本: ${NEXUS_VERSION}"
echo "  安装目录: ${NEXUS_HOME}/nexus"
echo "  数据目录: ${NEXUS_DATA}"
echo "  访问地址: http://localhost:8081"
echo ""
echo "下一步:"
echo "  1. 启动服务: ./scripts/start.sh"
echo "  2. 查看状态: ./scripts/status.sh"
echo "  3. 访问界面: open http://localhost:8081"
echo "  4. 获取密码: cat ${NEXUS_DATA}/admin.password"
echo ""
echo -e "${GREEN}✓ 安装成功！${NC}"
