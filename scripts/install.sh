#!/bin/bash
################################################################################
# Nexus Repository Manager 安装脚本
# 用途: 自动下载和安装 Nexus Repository Manager
# 使用: ./install.sh [version]
################################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置变量
NEXUS_VERSION="${1:-3.62.0-01}"  # 默认版本，可通过参数指定
NEXUS_HOME="/opt/nexus"
NEXUS_DATA="/var/nexus-data"
DOWNLOAD_URL="https://download.sonatype.com/nexus/3/nexus-${NEXUS_VERSION}-unix.tar.gz"
TEMP_DIR="/tmp/nexus-install"

# 打印标题
echo "========================================="
echo "  Nexus Repository Manager 安装程序"
echo "  版本: ${NEXUS_VERSION}"
echo "========================================="
echo ""

# 检查是否以 root 权限运行（某些操作需要）
if [[ $EUID -eq 0 ]]; then
    echo -e "${YELLOW}警告: 检测到以 root 用户运行${NC}"
    echo "建议使用普通用户运行此脚本，需要时会提示输入密码"
    read -p "是否继续? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 步骤 1: 运行环境检查
echo -e "${BLUE}[1/8]${NC} 检查系统环境..."
if [[ -f "$(dirname $0)/check-environment.sh" ]]; then
    bash "$(dirname $0)/check-environment.sh"
    if [[ $? -ne 0 ]]; then
        echo -e "${YELLOW}环境检查发现警告，但将继续安装${NC}"
        read -p "是否继续安装? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "安装已取消"
            exit 1
        fi
    fi
else
    echo -e "${YELLOW}未找到环境检查脚本，跳过检查${NC}"
fi
echo ""

# 步骤 2: 创建目录
echo -e "${BLUE}[2/8]${NC} 创建安装目录..."
sudo mkdir -p "${NEXUS_HOME}"
sudo mkdir -p "${NEXUS_DATA}"
sudo chown $(whoami) "${NEXUS_HOME}"
sudo chown $(whoami) "${NEXUS_DATA}"
echo -e "${GREEN}✓${NC} 目录创建完成"
echo ""

# 步骤 3: 下载 Nexus
echo -e "${BLUE}[3/8]${NC} 下载 Nexus ${NEXUS_VERSION}..."
mkdir -p "${TEMP_DIR}"
cd "${TEMP_DIR}"

if [[ -f "nexus-${NEXUS_VERSION}-unix.tar.gz" ]]; then
    echo -e "${YELLOW}安装包已存在，跳过下载${NC}"
else
    echo "下载地址: ${DOWNLOAD_URL}"
    if command -v wget &> /dev/null; then
        wget "${DOWNLOAD_URL}"
    elif command -v curl &> /dev/null; then
        curl -L -O "${DOWNLOAD_URL}"
    else
        echo -e "${RED}错误: 需要 wget 或 curl 命令${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓${NC} 下载完成"
fi
echo ""

# 步骤 4: 解压安装
echo -e "${BLUE}[4/8]${NC} 解压并安装..."
tar -xzf "nexus-${NEXUS_VERSION}-unix.tar.gz" -C "${NEXUS_HOME}"

# 创建符号链接
cd "${NEXUS_HOME}"
if [[ -L "nexus" ]]; then
    rm nexus
fi
ln -s "nexus-${NEXUS_VERSION}" nexus

# 同时解压 sonatype-work（如果存在）
if [[ -d "${NEXUS_HOME}/sonatype-work" ]]; then
    echo "检测到 sonatype-work 目录"
fi

echo -e "${GREEN}✓${NC} 解压完成"
echo ""

# 步骤 5: 配置 Nexus
echo -e "${BLUE}[5/8]${NC} 配置 Nexus..."

# 配置数据目录
echo "配置数据目录..."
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

# 配置应用端口
if [[ -f "${NEXUS_HOME}/nexus/etc/nexus-default.properties" ]]; then
    echo "配置应用端口..."
    sed -i.bak 's/application-port=8081/application-port=8081/' "${NEXUS_HOME}/nexus/etc/nexus-default.properties"
fi

# 设置执行权限
chmod +x "${NEXUS_HOME}/nexus/bin/nexus"

echo -e "${GREEN}✓${NC} 配置完成"
echo ""

# 步骤 6: 创建快捷脚本
echo -e "${BLUE}[6/8]${NC} 创建管理脚本..."

# 复制配置文件模板到项目目录
PROJECT_DIR="/Users/conalin/Documents/game/Maven"
mkdir -p "${PROJECT_DIR}/config"

# 保存配置文件副本
cp "${NEXUS_HOME}/nexus/bin/nexus.vmoptions" "${PROJECT_DIR}/config/"
cp "${NEXUS_HOME}/nexus/etc/nexus-default.properties" "${PROJECT_DIR}/config/" 2>/dev/null || true

echo -e "${GREEN}✓${NC} 脚本创建完成"
echo ""

# 步骤 7: 设置文件权限
echo -e "${BLUE}[7/8]${NC} 设置文件权限..."
chmod -R 755 "${NEXUS_HOME}/nexus"
chmod -R 755 "${NEXUS_DATA}"
echo -e "${GREEN}✓${NC} 权限设置完成"
echo ""

# 步骤 8: 清理临时文件
echo -e "${BLUE}[8/8]${NC} 清理临时文件..."
cd ~
# 可选：删除临时目录（保留安装包以便重新安装）
# rm -rf "${TEMP_DIR}"
echo -e "${GREEN}✓${NC} 清理完成"
echo ""

# 打印安装信息
echo "========================================="
echo "  安装完成！"
echo "========================================="
echo ""
echo "安装信息:"
echo "  版本: ${NEXUS_VERSION}"
echo "  安装目录: ${NEXUS_HOME}/nexus"
echo "  数据目录: ${NEXUS_DATA}"
echo "  访问地址: http://localhost:8081"
echo ""
echo "下一步操作:"
echo "  1. 启动服务: ./scripts/start.sh"
echo "  2. 查看状态: ./scripts/status.sh"
echo "  3. 访问 Web UI: open http://localhost:8081"
echo "  4. 获取初始密码: cat ${NEXUS_DATA}/admin.password"
echo ""
echo "提示:"
echo "  - 首次启动可能需要 1-2 分钟"
echo "  - 默认用户名: admin"
echo "  - 初始密码存储在: ${NEXUS_DATA}/admin.password"
echo "  - 请在首次登录后立即修改密码"
echo ""
echo -e "${GREEN}安装成功！${NC}"
