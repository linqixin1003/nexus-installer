# Nexus Repository Manager 安装指南

本文档提供 Nexus Repository Manager 的详细安装步骤。

## 📋 目录

- [系统要求](#系统要求)
- [安装前准备](#安装前准备)
- [安装 Java](#安装-java)
- [安装 Nexus](#安装-nexus)
- [配置 Nexus](#配置-nexus)
- [启动验证](#启动验证)
- [常见问题](#常见问题)

---

## 系统要求

### 硬件要求
- **CPU**: 至少 2 核心（推荐 4 核心）
- **内存**: 至少 4GB RAM（推荐 8GB）
- **磁盘**: 至少 10GB 可用空间（建议 50GB+）
- **网络**: 可访问互联网（用于代理 Maven Central）

### 软件要求
- **操作系统**: 
  - macOS 10.14+
  - Linux (Ubuntu 18.04+, CentOS 7+, Debian 9+)
  - Windows 10+ (需要调整脚本)
- **Java**: JDK 8 或更高版本（推荐 JDK 11 或 17）
- **权限**: sudo 权限（用于创建系统目录）

---

## 安装前准备

### 1. 检查系统环境

运行环境检查脚本：

```bash
cd nexus-installer
./scripts/check-environment.sh
```

该脚本会检查：
- ✅ 操作系统类型
- ✅ Java 版本
- ✅ 可用内存
- ✅ 可用磁盘空间
- ✅ 端口 8081 是否可用
- ✅ 网络连接（Maven Central）
- ✅ 必要的命令行工具（curl、tar）

### 2. 准备工作目录

项目将使用以下目录：
- `/opt/nexus` - Nexus 安装目录
- `/var/nexus-data` - Nexus 数据目录

这些目录会在安装时自动创建。

---

## 安装 Java

### macOS (使用 Homebrew)

```bash
# 安装 Homebrew（如果未安装）
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 安装 OpenJDK 11
brew install openjdk@11

# 配置环境变量
echo 'export PATH="/usr/local/opt/openjdk@11/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# 验证安装
java -version
```

### Ubuntu/Debian

```bash
# 更新包列表
sudo apt update

# 安装 OpenJDK 11
sudo apt install openjdk-11-jdk -y

# 验证安装
java -version
```

### CentOS/RHEL

```bash
# 安装 OpenJDK 11
sudo yum install java-11-openjdk-devel -y

# 验证安装
java -version
```

### 验证 Java 安装

确保输出类似：

```
openjdk version "11.0.x" 2023-xx-xx
OpenJDK Runtime Environment (build 11.0.x+x)
OpenJDK 64-Bit Server VM (build 11.0.x+x, mixed mode)
```

---

## 安装 Nexus

### 方式一：快速安装（推荐）

使用快速安装脚本，跳过环境检查：

```bash
./scripts/install-now.sh
```

该脚本会：
1. 创建安装目录 `/opt/nexus` 和数据目录 `/var/nexus-data`
2. 下载 Nexus 3.62.0-01 (约 200MB)
3. 解压到安装目录
4. 配置数据目录和 JVM 参数
5. 设置文件权限

### 方式二：标准安装（含环境检查）

使用标准安装脚本：

```bash
./scripts/install.sh
```

如果环境检查失败，会提示是否继续安装。

### 方式三：手动安装

如果自动脚本不适用，可以手动安装：

#### 步骤 1: 创建目录

```bash
sudo mkdir -p /opt/nexus
sudo mkdir -p /var/nexus-data
sudo chown $(whoami) /opt/nexus
sudo chown $(whoami) /var/nexus-data
```

#### 步骤 2: 下载 Nexus

```bash
cd /tmp
NEXUS_VERSION="3.62.0-01"
curl -L -O https://download.sonatype.com/nexus/3/nexus-${NEXUS_VERSION}-unix.tar.gz
```

#### 步骤 3: 解压

```bash
tar -xzf nexus-${NEXUS_VERSION}-unix.tar.gz -C /opt/nexus
cd /opt/nexus
ln -s nexus-${NEXUS_VERSION} nexus
```

#### 步骤 4: 配置数据目录

编辑 `/opt/nexus/nexus/bin/nexus.vmoptions`：

```properties
-Xms2G
-Xmx2G
-XX:MaxDirectMemorySize=2G
-XX:+UnlockDiagnosticVMOptions
-XX:+LogVMOutput
-XX:LogFile=/var/nexus-data/log/jvm.log
-XX:-OmitStackTraceInFastThrow
-Djava.net.preferIPv4Stack=true
-Dkaraf.home=.
-Dkaraf.base=.
-Dkaraf.etc=etc/karaf
-Djava.util.logging.config.file=etc/karaf/java.util.logging.properties
-Dkaraf.data=/var/nexus-data
-Dkaraf.log=/var/nexus-data/log
-Djava.io.tmpdir=/var/nexus-data/tmp
```

#### 步骤 5: 设置权限

```bash
chmod +x /opt/nexus/nexus/bin/nexus
chmod -R 755 /opt/nexus/nexus
chmod -R 755 /var/nexus-data
```

---

## 配置 Nexus

### 基础配置

默认配置已经可以使用，但您可以根据需要调整：

#### 修改端口

编辑 `/opt/nexus/nexus/etc/nexus-default.properties`：

```properties
# 修改默认端口（默认 8081）
application-port=8081

# 修改监听地址
application-host=0.0.0.0
```

#### 调整 JVM 内存

根据您的系统内存调整 `/opt/nexus/nexus/bin/nexus.vmoptions`：

```properties
# 小型环境 (4GB RAM)
-Xms1G
-Xmx1G
-XX:MaxDirectMemorySize=1G

# 中型环境 (8GB RAM)
-Xms2G
-Xmx2G
-XX:MaxDirectMemorySize=2G

# 大型环境 (16GB+ RAM)
-Xms4G
-Xmx4G
-XX:MaxDirectMemorySize=4G
```

### 创建专用用户（可选，Linux 推荐）

```bash
# 创建 nexus 用户
sudo useradd -r -m -U -d /opt/nexus -s /bin/bash nexus

# 设置目录所有权
sudo chown -R nexus:nexus /opt/nexus
sudo chown -R nexus:nexus /var/nexus-data

# 配置 Nexus 以 nexus 用户运行
# 编辑 /opt/nexus/nexus/bin/nexus.rc
echo 'run_as_user="nexus"' | sudo tee /opt/nexus/nexus/bin/nexus.rc
```

---

## 启动验证

### 启动 Nexus

```bash
./scripts/start.sh
```

或手动启动：

```bash
/opt/nexus/nexus/bin/nexus start
```

### 查看启动日志

```bash
tail -f /var/nexus-data/log/nexus.log
```

等待看到以下消息：

```
Started Sonatype Nexus OSS 3.x.x
```

这通常需要 1-2 分钟。

### 验证服务状态

```bash
./scripts/status.sh
```

或手动检查：

```bash
# 检查进程
ps aux | grep nexus

# 检查端口
lsof -i :8081

# 测试 HTTP 访问
curl -I http://localhost:8081
```

### 访问 Web UI

在浏览器中访问：

```
http://localhost:8081
```

或使用命令行打开：

```bash
open http://localhost:8081  # macOS
xdg-open http://localhost:8081  # Linux
```

### 首次登录

1. **获取初始密码**：

   ```bash
   cat /var/nexus-data/admin.password
   ```

2. **登录**：
   - 用户名: `admin`
   - 密码: 上一步获取的密码

3. **完成设置向导**：
   - 修改管理员密码（强制要求）
   - 配置匿名访问（生产环境建议禁用）
   - 完成配置

4. **删除初始密码文件**：

   ```bash
   rm -f /var/nexus-data/admin.password
   ```

---

## 常见问题

### 1. 端口 8081 被占用

**问题**: 启动失败，提示端口已被占用

**解决方案**:

```bash
# 查看占用进程
lsof -i :8081

# 终止占用进程（谨慎操作）
kill -9 <PID>

# 或修改 Nexus 端口
vi /opt/nexus/nexus/etc/nexus-default.properties
# 修改 application-port=8082
```

### 2. Java 版本不兼容

**问题**: 提示 Java 版本过低或不兼容

**解决方案**:

```bash
# 检查当前 Java 版本
java -version

# 安装正确版本的 Java（参考上文）

# 设置 JAVA_HOME（如果需要）
export JAVA_HOME=$(/usr/libexec/java_home -v 11)  # macOS
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk  # Linux
```

### 3. 内存不足

**问题**: 启动失败，OutOfMemoryError

**解决方案**:

```bash
# 降低 JVM 内存设置
vi /opt/nexus/nexus/bin/nexus.vmoptions
# 修改 -Xms 和 -Xmx 为更小的值（如 1G）
```

### 4. 权限问题

**问题**: 无法创建目录或写入文件

**解决方案**:

```bash
# 确保当前用户有权限
sudo chown -R $(whoami) /opt/nexus
sudo chown -R $(whoami) /var/nexus-data

# 或使用 nexus 用户
sudo chown -R nexus:nexus /opt/nexus
sudo chown -R nexus:nexus /var/nexus-data
```

### 5. 启动超时

**问题**: 启动时间过长或无响应

**解决方案**:

```bash
# 检查系统资源
top

# 查看详细日志
tail -f /var/nexus-data/log/nexus.log

# 如果磁盘 I/O 慢，考虑使用 SSD
# 如果内存不足，关闭其他应用程序
```

### 6. 网络无法访问

**问题**: 无法访问 http://localhost:8081

**解决方案**:

```bash
# 检查服务是否启动
./scripts/status.sh

# 检查防火墙设置
sudo ufw allow 8081/tcp  # Ubuntu
sudo firewall-cmd --add-port=8081/tcp --permanent  # CentOS

# 检查监听地址
netstat -an | grep 8081
```

---

## 下一步

安装完成后，建议：

1. 📖 阅读 [配置指南](./configuration.md) - 配置仓库和用户
2. 📖 阅读 [使用指南](./usage.md) - 日常使用和管理
3. 🔧 配置 [Maven 客户端](../README.md#配置-maven-客户端)
4. 💾 设置 [定期备份](../README.md#备份和恢复)
5. 🔐 配置 [安全设置](./configuration.md#安全配置)

---

**相关文档**:
- [README](../README.md) - 项目概述
- [配置指南](./configuration.md) - 详细配置
- [使用指南](./usage.md) - 日常使用
- [故障排查](./troubleshooting.md) - 问题解决
