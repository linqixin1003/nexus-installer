#!/bin/bash
################################################################################
# 环境检查脚本
# 用途: 检查系统是否满足运行 Nexus Repository Manager 的要求
# 使用: ./check-environment.sh
################################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 打印标题
echo "========================================="
echo "  Nexus Repository 环境检查工具"
echo "========================================="
echo ""

# 检查项计数
PASS=0
FAIL=0
WARN=0

# 检查操作系统
echo -n "检查操作系统... "
OS_TYPE=$(uname -s)
if [[ "$OS_TYPE" == "Darwin" ]]; then
    echo -e "${GREEN}✓${NC} macOS"
    ((PASS++))
elif [[ "$OS_TYPE" == "Linux" ]]; then
    echo -e "${GREEN}✓${NC} Linux"
    ((PASS++))
else
    echo -e "${YELLOW}!${NC} $OS_TYPE (未完全测试)"
    ((WARN++))
fi

# 检查 Java 安装
echo -n "检查 Java 安装... "
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -n 1 | awk -F '"' '{print $2}')
    echo -e "${GREEN}✓${NC} Java $JAVA_VERSION"
    ((PASS++))
    
    # 检查 Java 版本
    echo -n "检查 Java 版本... "
    MAJOR_VERSION=$(echo $JAVA_VERSION | cut -d. -f1)
    if [[ $MAJOR_VERSION == "1" ]]; then
        MAJOR_VERSION=$(echo $JAVA_VERSION | cut -d. -f2)
    fi
    
    if [[ $MAJOR_VERSION -ge 8 ]]; then
        echo -e "${GREEN}✓${NC} 版本满足要求 (>= 8)"
        ((PASS++))
    else
        echo -e "${RED}✗${NC} 版本过低，需要 JDK 8 或更高版本"
        ((FAIL++))
    fi
else
    echo -e "${RED}✗${NC} 未安装"
    echo "  请安装 Java JDK 8 或更高版本"
    echo "  推荐使用: brew install openjdk@11"
    ((FAIL++))
fi

# 检查可用内存
echo -n "检查可用内存... "
if [[ "$OS_TYPE" == "Darwin" ]]; then
    # macOS
    FREE_MEM=$(vm_stat | grep "Pages free" | awk '{print $3}' | tr -d '.')
    PAGE_SIZE=$(vm_stat | grep "page size" | awk '{print $8}')
    FREE_MB=$((FREE_MEM * PAGE_SIZE / 1024 / 1024))
elif [[ "$OS_TYPE" == "Linux" ]]; then
    # Linux
    FREE_MB=$(free -m | grep Mem | awk '{print $7}')
fi

if [[ $FREE_MB -ge 4096 ]]; then
    echo -e "${GREEN}✓${NC} ${FREE_MB}MB 可用"
    ((PASS++))
elif [[ $FREE_MB -ge 2048 ]]; then
    echo -e "${YELLOW}!${NC} ${FREE_MB}MB 可用 (建议至少 4GB)"
    ((WARN++))
else
    echo -e "${RED}✗${NC} ${FREE_MB}MB 可用 (不足，建议至少 4GB)"
    ((FAIL++))
fi

# 检查磁盘空间
echo -n "检查磁盘空间... "
if [[ "$OS_TYPE" == "Darwin" ]]; then
    FREE_SPACE=$(df -g / | tail -1 | awk '{print $4}')
    UNIT="GB"
elif [[ "$OS_TYPE" == "Linux" ]]; then
    FREE_SPACE=$(df -BG / | tail -1 | awk '{print $4}' | tr -d 'G')
    UNIT="GB"
fi

if [[ $FREE_SPACE -ge 10 ]]; then
    echo -e "${GREEN}✓${NC} ${FREE_SPACE}${UNIT} 可用"
    ((PASS++))
elif [[ $FREE_SPACE -ge 5 ]]; then
    echo -e "${YELLOW}!${NC} ${FREE_SPACE}${UNIT} 可用 (建议至少 10GB)"
    ((WARN++))
else
    echo -e "${RED}✗${NC} ${FREE_SPACE}${UNIT} 可用 (不足，建议至少 10GB)"
    ((FAIL++))
fi

# 检查端口 8081 是否被占用
echo -n "检查端口 8081... "
if lsof -Pi :8081 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${RED}✗${NC} 端口已被占用"
    echo "  占用进程:"
    lsof -Pi :8081 -sTCP:LISTEN
    ((FAIL++))
else
    echo -e "${GREEN}✓${NC} 端口可用"
    ((PASS++))
fi

# 检查网络连接
echo -n "检查网络连接 (Maven Central)... "
if curl -s --connect-timeout 5 -I https://repo1.maven.org/maven2/ > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} 可访问"
    ((PASS++))
else
    echo -e "${YELLOW}!${NC} 无法访问 (可能影响代理仓库功能)"
    ((WARN++))
fi

# 检查必要的命令行工具
echo ""
echo "检查必要的命令行工具:"

check_command() {
    local cmd=$1
    local required=$2
    echo -n "  $cmd... "
    if command -v $cmd &> /dev/null; then
        echo -e "${GREEN}✓${NC}"
        ((PASS++))
    else
        if [[ "$required" == "required" ]]; then
            echo -e "${RED}✗${NC} 未安装 (必需)"
            ((FAIL++))
        else
            echo -e "${YELLOW}!${NC} 未安装 (可选)"
            ((WARN++))
        fi
    fi
}

check_command "curl" "required"
check_command "tar" "required"
check_command "wget" "optional"
check_command "maven" "optional"

# 检查目录权限
echo ""
echo "检查目录权限:"

check_directory() {
    local dir=$1
    echo -n "  $dir... "
    if [[ -d "$dir" ]]; then
        if [[ -w "$dir" ]]; then
            echo -e "${GREEN}✓${NC} 存在且可写"
            ((PASS++))
        else
            echo -e "${YELLOW}!${NC} 存在但不可写"
            ((WARN++))
        fi
    else
        echo -e "${YELLOW}!${NC} 不存在 (将在安装时创建)"
        ((WARN++))
    fi
}

check_directory "/opt"
check_directory "/var"

# 打印总结
echo ""
echo "========================================="
echo "  检查总结"
echo "========================================="
echo -e "${GREEN}通过: $PASS${NC}"
echo -e "${YELLOW}警告: $WARN${NC}"
echo -e "${RED}失败: $FAIL${NC}"
echo ""

if [[ $FAIL -eq 0 ]]; then
    echo -e "${GREEN}✓ 系统满足 Nexus 运行要求${NC}"
    if [[ $WARN -gt 0 ]]; then
        echo -e "${YELLOW}! 存在一些警告，但不影响基本功能${NC}"
    fi
    exit 0
else
    echo -e "${RED}✗ 系统不满足 Nexus 运行要求，请解决上述问题${NC}"
    exit 1
fi
