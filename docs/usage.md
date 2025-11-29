# Nexus Repository Manager 使用指南

本文档提供 Nexus Repository Manager 的日常使用和管理指南。

## 📋 目录

- [日常操作](#日常操作)
- [Maven 集成](#maven-集成)
- [制品管理](#制品管理)
- [用户管理](#用户管理)
- [监控和维护](#监控和维护)
- [备份和恢复](#备份和恢复)

---

## 日常操作

### 服务管理

#### 启动服务

```bash
./scripts/start.sh
```

或手动启动：

```bash
/opt/nexus/nexus/bin/nexus start
```

#### 停止服务

```bash
./scripts/stop.sh
```

或手动停止：

```bash
/opt/nexus/nexus/bin/nexus stop
```

#### 重启服务

```bash
./scripts/stop.sh && ./scripts/start.sh
```

或：

```bash
/opt/nexus/nexus/bin/nexus restart
```

#### 查看状态

```bash
./scripts/status.sh
```

输出示例：

```
=========================================
  Nexus Repository Manager 状态
=========================================

安装状态: ✓ 已安装
  版本: 3.62.0-01
  安装目录: /opt/nexus/nexus

进程状态: ✓ 运行中
  进程 ID: 12345
  内存使用: 2048MB
  运行时间: 2 days

Web 服务: ✓ 可访问
  URL: http://localhost:8081
```

### 查看日志

#### 应用日志

```bash
# 实时查看
tail -f /var/nexus-data/log/nexus.log

# 查看最后 100 行
tail -100 /var/nexus-data/log/nexus.log

# 搜索错误
grep ERROR /var/nexus-data/log/nexus.log
```

#### JVM 日志

```bash
tail -f /var/nexus-data/log/jvm.log
```

#### 请求日志

```bash
tail -f /var/nexus-data/log/request.log
```

---

## Maven 集成

### 配置 Maven 客户端

#### 1. 复制配置模板

```bash
mkdir -p ~/.m2
cp config/settings.xml ~/.m2/settings.xml
```

#### 2. 修改密码

编辑 `~/.m2/settings.xml`，替换所有 `your-password-here` 为实际密码。

#### 3. 完整配置示例

```xml
<?xml version="1.0" encoding="UTF-8"?>
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">
  
  <!-- 服务器认证 -->
  <servers>
    <server>
      <id>nexus-releases</id>
      <username>admin</username>
      <password>your-actual-password</password>
    </server>
    <server>
      <id>nexus-snapshots</id>
      <username>admin</username>
      <password>your-actual-password</password>
    </server>
  </servers>

  <!-- 镜像配置 -->
  <mirrors>
    <mirror>
      <id>nexus</id>
      <mirrorOf>central</mirrorOf>
      <url>http://localhost:8081/repository/maven-public/</url>
    </mirror>
  </mirrors>

  <!-- Profile -->
  <profiles>
    <profile>
      <id>nexus</id>
      <repositories>
        <repository>
          <id>nexus-public</id>
          <url>http://localhost:8081/repository/maven-public/</url>
          <releases><enabled>true</enabled></releases>
          <snapshots><enabled>true</enabled></snapshots>
        </repository>
      </repositories>
    </profile>
  </profiles>

  <activeProfiles>
    <activeProfile>nexus</activeProfile>
  </activeProfiles>
</settings>
```

### 在项目中使用

#### 配置 pom.xml 发布制品

```xml
<project>
  <!-- ... 其他配置 ... -->
  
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
</project>
```

#### 下载依赖

```bash
# Maven 会自动从 Nexus 下载依赖
mvn clean install
```

#### 发布制品

```bash
# 发布到 Nexus
mvn clean deploy
```

### Gradle 集成

#### settings.gradle

```groovy
pluginManagement {
    repositories {
        maven {
            url "http://localhost:8081/repository/maven-public/"
            credentials {
                username "admin"
                password "your-password"
            }
        }
    }
}
```

#### build.gradle

```groovy
repositories {
    maven {
        url "http://localhost:8081/repository/maven-public/"
        credentials {
            username "admin"
            password "your-password"
        }
    }
}

publishing {
    publications {
        maven(MavenPublication) {
            from components.java
        }
    }
    repositories {
        maven {
            def releasesRepoUrl = "http://localhost:8081/repository/maven-releases/"
            def snapshotsRepoUrl = "http://localhost:8081/repository/maven-snapshots/"
            url = version.endsWith('SNAPSHOT') ? snapshotsRepoUrl : releasesRepoUrl
            credentials {
                username "admin"
                password "your-password"
            }
        }
    }
}
```

---

## 制品管理

### 浏览制品

1. 登录 Nexus Web UI
2. 点击左侧 **Browse** 按钮
3. 选择仓库（如 `maven-releases`）
4. 浏览目录结构

### 搜索制品

#### 通过 Web UI 搜索

1. 点击顶部搜索框
2. 输入关键词：
   - GroupId: `com.example`
   - ArtifactId: `my-app`
   - Version: `1.0.0`

#### 通过 REST API 搜索

```bash
# 搜索制品
curl -u admin:password "http://localhost:8081/service/rest/v1/search?repository=maven-releases&name=my-app"

# 搜索特定版本
curl -u admin:password "http://localhost:8081/service/rest/v1/search?repository=maven-releases&group=com.example&name=my-app&version=1.0.0"
```

### 上传制品

#### 通过 Web UI 上传

1. 进入仓库浏览页面
2. 点击 **Upload component**
3. 选择仓库
4. 填写 GAV 坐标：
   - **G**roupId: `com.example`
   - **A**rtifactId: `my-app`
   - **V**ersion: `1.0.0`
5. 选择文件上传

#### 通过命令行上传

```bash
# 使用 curl 上传
curl -v -u admin:password \
  --upload-file target/my-app-1.0.0.jar \
  "http://localhost:8081/repository/maven-releases/com/example/my-app/1.0.0/my-app-1.0.0.jar"

# 上传 POM
curl -v -u admin:password \
  --upload-file pom.xml \
  "http://localhost:8081/repository/maven-releases/com/example/my-app/1.0.0/my-app-1.0.0.pom"
```

### 删除制品

#### 通过 Web UI 删除

1. 浏览到制品位置
2. 点击制品
3. 点击 **Delete component**
4. 确认删除

#### 通过 REST API 删除

```bash
# 获取组件 ID
COMPONENT_ID=$(curl -u admin:password \
  "http://localhost:8081/service/rest/v1/search?repository=maven-releases&name=my-app" \
  | jq -r '.items[0].id')

# 删除组件
curl -X DELETE -u admin:password \
  "http://localhost:8081/service/rest/v1/components/${COMPONENT_ID}"
```

### 下载制品

#### 通过浏览器下载

直接访问制品 URL：

```
http://localhost:8081/repository/maven-releases/com/example/my-app/1.0.0/my-app-1.0.0.jar
```

#### 通过命令行下载

```bash
curl -u admin:password -O \
  "http://localhost:8081/repository/maven-releases/com/example/my-app/1.0.0/my-app-1.0.0.jar"
```

---

## 用户管理

### 创建用户

1. 进入 **Security** → **Users**
2. 点击 **Create local user**
3. 填写信息：
   ```
   ID: developer1
   First name: John
   Last name: Doe
   Email: john.doe@example.com
   Password: (强密码)
   Status: Active
   Roles: nx-anonymous, custom-role
   ```
4. 点击 **Create user**

### 修改用户

1. 在用户列表中找到用户
2. 点击用户名
3. 修改信息（密码、角色等）
4. 点击 **Save**

### 禁用用户

1. 编辑用户
2. 将 **Status** 改为 **Disabled**
3. 保存

### 重置密码

#### 管理员重置

1. 编辑用户
2. 输入新密码
3. 保存

#### 用户自助重置（需配置邮件）

1. 配置 SMTP 设置
2. 用户点击登录页面的 "Forgot password"
3. 收到重置邮件

### 创建自定义角色

1. 进入 **Security** → **Roles**
2. 点击 **Create role** → **Nexus role**
3. 配置：
   ```
   Role ID: developer-read-only
   Role name: Developer Read Only
   Description: Read-only access to Maven repositories
   ```
4. 添加权限（Privileges）
5. 保存

---

## 监控和维护

### 系统信息

#### 查看系统状态

1. 进入 **Administration** → **System Information**
2. 查看：
   - Nexus 版本
   - Java 版本
   - 操作系统信息
   - 可用内存
   - 磁盘空间

#### 查看度量指标

1. 进入 **Administration** → **Support** → **Metrics**
2. 查看：
   - JVM 内存使用
   - 线程数
   - 请求统计
   - 缓存命中率

### 磁盘空间管理

#### 查看 Blob Store 使用情况

1. 进入 **Repository** → **Blob Stores**
2. 查看各 Blob Store 的大小和可用空间

#### 清理未使用的制品

```bash
# 通过 Web UI
1. Repository → Cleanup Policies
2. 创建清理策略
3. 关联到仓库
4. System → Tasks → 运行清理任务

# 或手动删除
```

### 定时任务管理

#### 查看任务

1. 进入 **System** → **Tasks**
2. 查看所有任务及其状态

#### 创建定时任务

常用任务类型：

- **Admin - Compact blob store**: 压缩 Blob Store
- **Repository - Purge unused components**: 清理未使用组件
- **Admin - Export databases for backup**: 导出数据库

示例 - 创建每日清理任务：

```
Task type: Repository - Purge unused components
Task name: Daily Cleanup
Task frequency: Daily at 02:00
Repository: maven-snapshots
Last used: 30 days
```

### 日志管理

#### 配置日志级别

1. 进入 **Support** → **Logging**
2. 修改日志级别：
   - DEBUG: 调试信息
   - INFO: 常规信息
   - WARN: 警告
   - ERROR: 错误

#### 日志文件轮转

Nexus 自动轮转日志文件，配置在：

```
/opt/nexus/nexus/etc/logback/logback.xml
```

---

## 备份和恢复

### 创建备份

#### 使用备份脚本

```bash
# 完整备份（停止服务）
./scripts/backup.sh

# 按提示选择是否停止服务
```

#### 手动备份

```bash
# 停止服务
./scripts/stop.sh

# 创建备份
tar -czf nexus-backup-$(date +%Y%m%d).tar.gz \
  -C /var nexus-data

# 启动服务
./scripts/start.sh
```

### 备份内容

备份应包含：
- ✅ `/var/nexus-data/db` - 数据库
- ✅ `/var/nexus-data/blobs` - 制品存储
- ✅ `/var/nexus-data/etc` - 配置文件
- ❌ `/var/nexus-data/tmp` - 临时文件（可排除）
- ❌ `/var/nexus-data/log` - 日志文件（可排除）

### 恢复备份

```bash
# 停止服务
./scripts/stop.sh

# 清空当前数据
sudo rm -rf /var/nexus-data/*

# 解压备份
sudo tar -xzf backup/nexus-backup-20251129.tar.gz -C /var

# 设置权限
sudo chown -R $(whoami) /var/nexus-data

# 启动服务
./scripts/start.sh
```

### 备份策略建议

```bash
# 添加到 crontab
crontab -e

# 每日备份（凌晨 2 点）
0 2 * * * /path/to/nexus-installer/scripts/backup.sh

# 每周完整备份（周日凌晨 3 点）
0 3 * * 0 /path/to/nexus-installer/scripts/backup.sh
```

### 异地备份

```bash
# 同步到远程服务器
rsync -avz /path/to/backup/ \
  user@remote-server:/backup/nexus/

# 或使用云存储
aws s3 sync /path/to/backup/ \
  s3://my-bucket/nexus-backups/
```

---

## 常用脚本

### 批量上传制品

```bash
#!/bin/bash
# upload-artifacts.sh

NEXUS_URL="http://localhost:8081"
REPO="maven-releases"
USER="admin"
PASS="password"

for jar in *.jar; do
  # 提取 GAV 信息
  # ... (根据实际情况调整)
  
  curl -v -u $USER:$PASS \
    --upload-file "$jar" \
    "$NEXUS_URL/repository/$REPO/$GROUP_PATH/$ARTIFACT/$VERSION/$jar"
done
```

### 检查仓库健康状态

```bash
#!/bin/bash
# check-repo-health.sh

curl -u admin:password \
  "http://localhost:8081/service/rest/v1/repositories" \
  | jq '.[] | {name: .name, type: .type, online: .online}'
```

### 清理旧的 SNAPSHOT

```bash
#!/bin/bash
# cleanup-old-snapshots.sh

# 删除 30 天前的 SNAPSHOT
find /var/nexus-data/blobs -name "*SNAPSHOT*" \
  -mtime +30 -delete
```

---

## 下一步

- 📖 阅读 [故障排查指南](./troubleshooting.md) - 解决常见问题
- 🔒 配置 [安全设置](./configuration.md#安全配置) - 加强安全
- 📊 设置监控和告警 - 生产环境必备

---

**相关文档**:
- [安装指南](./installation.md) - 安装步骤
- [配置指南](./configuration.md) - 详细配置
- [故障排查](./troubleshooting.md) - 问题解决
