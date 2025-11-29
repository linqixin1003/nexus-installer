# 实施计划: Nexus Repository Manager 本地部署

## 技术栈选择

### 核心组件
- **仓库管理器**: Sonatype Nexus Repository Manager OSS 3.x (最新稳定版)
- **Java 运行环境**: OpenJDK 8 或更高版本（推荐 JDK 11 或 17）
- **操作系统**: macOS (也支持 Linux 和 Windows)
- **脚本语言**: Bash (用于自动化脚本)

### 支持工具
- **Maven**: Apache Maven 3.6+ (客户端工具)
- **curl/wget**: 用于下载 Nexus 安装包
- **文本编辑器**: 用于编辑配置文件

### 为什么选择这些技术
- **Nexus OSS**: 免费开源、功能强大、社区活跃、文档完善
- **直接安装**: 相比 Docker 更适合生产环境，资源占用少，启动快速，便于调试
- **OpenJDK**: 免费、稳定、与 Nexus 兼容性好
- **Bash**: macOS 原生支持，无需额外安装

## 架构设计

### 目录结构
```
/opt/nexus/                    # Nexus 安装目录
├── nexus-3.x.x/              # Nexus 程序文件
│   ├── bin/                  # 可执行文件
│   │   └── nexus            # 启动脚本
│   ├── etc/                  # 配置文件
│   │   ├── nexus.properties # 主配置文件
│   │   └── nexus.vmoptions  # JVM 参数
│   ├── lib/                  # 依赖库
│   └── public/               # Web UI 资源
└── sonatype-work/            # 工作目录（可选）

/var/nexus-data/              # 数据目录（推荐独立）
├── db/                       # 数据库文件
├── blobs/                    # 制品存储
├── log/                      # 日志文件
└── tmp/                      # 临时文件

/Users/conalin/Documents/game/Maven/  # 项目目录
├── docs/                     # 文档
│   ├── installation.md      # 安装指南
│   ├── configuration.md     # 配置指南
│   ├── usage.md             # 使用指南
│   └── troubleshooting.md   # 故障排查
├── config/                   # 配置文件模板
│   ├── nexus.properties     # Nexus 配置模板
│   ├── nexus.vmoptions      # JVM 配置模板
│   ├── settings.xml         # Maven 配置模板
│   └── com.sonatype.nexus.plist  # macOS 服务配置
├── scripts/                  # 自动化脚本
│   ├── install.sh           # 安装脚本
│   ├── start.sh             # 启动脚本
│   ├── stop.sh              # 停止脚本
│   ├── status.sh            # 状态检查脚本
│   └── backup.sh            # 备份脚本
└── backup/                   # 备份目录
```

### 网络架构
```
[Maven Client] --> [Nexus:8081] --> [Maven Central]
                                 --> [Local Storage]
```

### 数据流
1. **依赖下载流程**: Maven Client -> Nexus (检查本地缓存) -> Maven Central -> Nexus (缓存) -> Maven Client
2. **制品发布流程**: Maven Client -> Nexus (认证) -> 私有仓库 -> 本地存储
3. **Web 管理流程**: 浏览器 -> Nexus Web UI (8081端口) -> Nexus 后端 -> 数据目录

## 实施步骤

### 阶段 1: 环境准备

#### 1.1 检查系统要求
- 验证 Java 版本: `java -version`
- 检查可用内存: `top` 或 `vm_stat`
- 检查磁盘空间: `df -h`
- 确认网络连接: `curl -I https://repo1.maven.org/maven2/`

#### 1.2 安装 Java (如果未安装)
```bash
# 使用 Homebrew 安装 OpenJDK
brew install openjdk@11

# 配置环境变量
echo 'export PATH="/usr/local/opt/openjdk@11/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

#### 1.3 创建目录结构
```bash
# 创建安装目录
sudo mkdir -p /opt/nexus
sudo chown $(whoami) /opt/nexus

# 创建数据目录
sudo mkdir -p /var/nexus-data
sudo chown $(whoami) /var/nexus-data

# 创建项目目录
mkdir -p ~/Documents/game/Maven/{docs,config,scripts,backup}
```

### 阶段 2: 下载和安装 Nexus

#### 2.1 下载 Nexus
```bash
cd /tmp
# 获取最新版本下载链接
NEXUS_VERSION="3.62.0-01"  # 示例版本，实际使用时获取最新版本
wget https://download.sonatype.com/nexus/3/nexus-${NEXUS_VERSION}-unix.tar.gz
```

#### 2.2 解压和安装
```bash
# 解压到安装目录
tar -xzf nexus-${NEXUS_VERSION}-unix.tar.gz -C /opt/nexus

# 创建符号链接（便于升级）
cd /opt/nexus
ln -s nexus-${NEXUS_VERSION} nexus
```

#### 2.3 验证安装
```bash
# 检查目录结构
ls -la /opt/nexus/nexus/
# 应该看到 bin, etc, lib, public 等目录
```

### 阶段 3: 配置 Nexus

#### 3.1 配置数据目录
编辑 `/opt/nexus/nexus/bin/nexus.vmoptions`:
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

#### 3.2 配置应用属性
编辑 `/opt/nexus/nexus/etc/nexus-default.properties`:
```properties
# 应用端口
application-port=8081

# 应用主机（0.0.0.0 表示允许所有网络访问）
application-host=0.0.0.0

# Nexus 工作目录
nexus-work=/var/nexus-data

# Nexus 上下文路径（默认为 /）
nexus-context-path=/
```

#### 3.3 创建运行用户（可选，推荐）
```bash
# 创建 nexus 用户
sudo dscl . -create /Users/nexus
sudo dscl . -create /Users/nexus UserShell /bin/bash
sudo dscl . -create /Users/nexus RealName "Nexus Repository Manager"
sudo dscl . -create /Users/nexus UniqueID 1001
sudo dscl . -create /Users/nexus PrimaryGroupID 1001

# 设置目录权限
sudo chown -R nexus:staff /opt/nexus
sudo chown -R nexus:staff /var/nexus-data
```

### 阶段 4: 启动和初始化

#### 4.1 启动 Nexus
```bash
# 以前台模式启动（用于测试）
/opt/nexus/nexus/bin/nexus run

# 或以后台模式启动
/opt/nexus/nexus/bin/nexus start
```

#### 4.2 监控启动过程
```bash
# 查看日志
tail -f /var/nexus-data/log/nexus.log

# 等待看到 "Started Sonatype Nexus" 消息
```

#### 4.3 访问 Web UI
- 打开浏览器访问: `http://localhost:8081`
- 首次访问可能需要等待 1-2 分钟

#### 4.4 获取初始密码
```bash
# 初始管理员密码存储在此文件中
cat /var/nexus-data/admin.password
```

#### 4.5 完成初始化向导
1. 使用用户名 `admin` 和上述密码登录
2. 按照向导修改管理员密码
3. 选择是否启用匿名访问（建议禁用）
4. 完成设置

### 阶段 5: 配置仓库

#### 5.1 创建私有仓库
通过 Web UI:
1. 点击顶部的 ⚙️ 设置图标
2. 选择 "Repository" -> "Repositories"
3. 点击 "Create repository"
4. 选择 "maven2 (hosted)"
5. 配置:
   - Name: `maven-releases`
   - Version policy: `Release`
   - Deployment policy: `Allow redeploy`
6. 再创建一个用于快照:
   - Name: `maven-snapshots`
   - Version policy: `Snapshot`

#### 5.2 配置代理仓库
默认已包含 `maven-central` 代理仓库，验证其配置:
1. 检查 Remote storage: `https://repo1.maven.org/maven2/`
2. 确保 Auto blocking enabled
3. 测试连接

#### 5.3 配置组仓库
默认已包含 `maven-public` 组仓库，添加私有仓库:
1. 编辑 `maven-public`
2. 在 Group 中添加 `maven-releases` 和 `maven-snapshots`
3. 保存

### 阶段 6: 配置 Maven 客户端

#### 6.1 配置 settings.xml
创建或编辑 `~/.m2/settings.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0
          http://maven.apache.org/xsd/settings-1.0.0.xsd">
  
  <!-- 配置认证信息 -->
  <servers>
    <server>
      <id>nexus-releases</id>
      <username>admin</username>
      <password>your-password-here</password>
    </server>
    <server>
      <id>nexus-snapshots</id>
      <username>admin</username>
      <password>your-password-here</password>
    </server>
  </servers>

  <!-- 配置镜像 -->
  <mirrors>
    <mirror>
      <id>nexus</id>
      <mirrorOf>*</mirrorOf>
      <url>http://localhost:8081/repository/maven-public/</url>
    </mirror>
  </mirrors>

  <!-- 配置 profile -->
  <profiles>
    <profile>
      <id>nexus</id>
      <repositories>
        <repository>
          <id>central</id>
          <url>http://localhost:8081/repository/maven-public/</url>
          <releases><enabled>true</enabled></releases>
          <snapshots><enabled>true</enabled></snapshots>
        </repository>
      </repositories>
      <pluginRepositories>
        <pluginRepository>
          <id>central</id>
          <url>http://localhost:8081/repository/maven-public/</url>
          <releases><enabled>true</enabled></releases>
          <snapshots><enabled>true</enabled></snapshots>
        </pluginRepository>
      </pluginRepositories>
    </profile>
  </profiles>

  <!-- 激活 profile -->
  <activeProfiles>
    <activeProfile>nexus</activeProfile>
  </activeProfiles>
</settings>
```

#### 6.2 配置项目 pom.xml
在项目的 `pom.xml` 中添加发布配置:

```xml
<distributionManagement>
  <repository>
    <id>nexus-releases</id>
    <name>Nexus Release Repository</name>
    <url>http://localhost:8081/repository/maven-releases/</url>
  </repository>
  <snapshotRepository>
    <id>nexus-snapshots</id>
    <name>Nexus Snapshot Repository</name>
    <url>http://localhost:8081/repository/maven-snapshots/</url>
  </snapshotRepository>
</distributionManagement>
```

#### 6.3 测试配置
```bash
# 测试依赖下载
mvn clean install

# 测试制品发布
mvn deploy
```

### 阶段 7: 配置系统服务

#### 7.1 创建 launchd 配置文件
创建 `/Library/LaunchDaemons/com.sonatype.nexus.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" 
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.sonatype.nexus</string>
  
  <key>ProgramArguments</key>
  <array>
    <string>/opt/nexus/nexus/bin/nexus</string>
    <string>start</string>
  </array>
  
  <key>RunAtLoad</key>
  <true/>
  
  <key>KeepAlive</key>
  <true/>
  
  <key>StandardOutPath</key>
  <string>/var/nexus-data/log/launchd-stdout.log</string>
  
  <key>StandardErrorPath</key>
  <string>/var/nexus-data/log/launchd-stderr.log</string>
  
  <key>WorkingDirectory</key>
  <string>/opt/nexus/nexus</string>
</dict>
</plist>
```

#### 7.2 加载服务
```bash
# 加载服务
sudo launchctl load /Library/LaunchDaemons/com.sonatype.nexus.plist

# 启动服务
sudo launchctl start com.sonatype.nexus

# 检查状态
sudo launchctl list | grep nexus
```

### 阶段 8: 备份和维护

#### 8.1 创建备份脚本
创建 `scripts/backup.sh`:

```bash
#!/bin/bash
BACKUP_DIR="/Users/conalin/Documents/game/Maven/backup"
DATE=$(date +%Y%m%d_%H%M%S)
NEXUS_DATA="/var/nexus-data"

# 停止 Nexus
/opt/nexus/nexus/bin/nexus stop

# 等待完全停止
sleep 10

# 备份数据
tar -czf "${BACKUP_DIR}/nexus-backup-${DATE}.tar.gz" -C /var nexus-data

# 启动 Nexus
/opt/nexus/nexus/bin/nexus start

echo "备份完成: nexus-backup-${DATE}.tar.gz"
```

#### 8.2 配置定期清理
通过 Nexus Web UI 配置:
1. Settings -> System -> Tasks
2. Create task -> "Admin - Compact blob store"
3. 配置定期执行

## 验证清单

### 安装验证
- [ ] Java 版本正确 (≥ JDK 8)
- [ ] Nexus 文件完整解压
- [ ] 目录权限配置正确
- [ ] 配置文件修改完成

### 运行验证
- [ ] Nexus 进程正常启动
- [ ] Web UI 可以访问 (http://localhost:8081)
- [ ] 成功登录管理界面
- [ ] 所有默认仓库正常

### 功能验证
- [ ] 私有仓库创建成功
- [ ] Maven 客户端配置完成
- [ ] 依赖可以从 Nexus 下载
- [ ] 制品可以发布到私有仓库
- [ ] 代理仓库正常工作

### 系统验证
- [ ] 系统服务配置完成
- [ ] 开机自启动正常
- [ ] 备份脚本可以执行
- [ ] 日志记录正常

## 风险和缓解措施

### 风险 1: 端口冲突
- **缓解**: 在安装前检查端口占用，提供修改端口的配置指南

### 风险 2: 内存不足
- **缓解**: 在安装前检查系统内存，提供调整 JVM 内存的指南

### 风险 3: 磁盘空间不足
- **缓解**: 预估空间需求，配置定期清理任务，提供监控方案

### 风险 4: Java 版本不兼容
- **缓解**: 在安装脚本中检查 Java 版本，提供安装指南

### 风险 5: 网络无法访问 Maven Central
- **缓解**: 提供离线安装方案，配置备用镜像源

### 风险 6: 数据丢失
- **缓解**: 提供完整的备份和恢复方案，建议定期备份

## 性能优化建议

1. **JVM 调优**
   - 根据实际负载调整堆内存大小
   - 使用 G1GC 垃圾回收器（JDK 9+）

2. **存储优化**
   - 使用 SSD 存储数据目录
   - 定期清理未使用的制品

3. **网络优化**
   - 配置适当的连接超时时间
   - 使用 CDN 或多个代理源

4. **索引优化**
   - 定期重建搜索索引
   - 配置合适的索引更新频率

## 下一步计划

1. **短期 (1-2 周)**
   - 完成基础安装和配置
   - 配置主要的 Maven 仓库
   - 编写完整的操作文档

2. **中期 (1-2 个月)**
   - 配置用户和权限管理
   - 集成 CI/CD 流程
   - 建立监控和告警机制

3. **长期 (3-6 个月)**
   - 添加其他格式仓库（npm、Docker等）
   - 实施高可用方案
   - 优化性能和安全策略
