# Nexus Repository Manager 故障排查指南

本文档提供 Nexus Repository Manager 的常见问题和解决方案。

## 📋 目录

- [启动问题](#启动问题)
- [连接问题](#连接问题)
- [性能问题](#性能问题)
- [Maven 集成问题](#maven-集成问题)
- [权限问题](#权限问题)
- [存储问题](#存储问题)
- [其他问题](#其他问题)

---

## 启动问题

### 问题 1: 服务无法启动

**症状**:
- 运行 `./scripts/start.sh` 后服务没有启动
- 进程不存在

**排查步骤**:

```bash
# 1. 检查 Java 是否安装
java -version

# 2. 查看错误日志
tail -100 /var/nexus-data/log/nexus.log

# 3. 检查 JVM 日志
tail -100 /var/nexus-data/log/jvm.log

# 4. 检查端口是否被占用
lsof -i :8081
```

**常见原因和解决方案**:

#### 原因 1: Java 未安装或版本过低

```bash
# 安装 Java
# macOS
brew install openjdk@11

# Ubuntu
sudo apt install openjdk-11-jdk

# 验证
java -version
```

#### 原因 2: 端口被占用

```bash
# 查找占用进程
lsof -i :8081

# 终止进程（谨慎）
kill -9 <PID>

# 或修改 Nexus 端口
vi /opt/nexus/nexus/etc/nexus-default.properties
# 修改 application-port=8082
```

#### 原因 3: 权限不足

```bash
# 检查目录权限
ls -la /opt/nexus
ls -la /var/nexus-data

# 修复权限
sudo chown -R $(whoami) /opt/nexus
sudo chown -R $(whoami) /var/nexus-data
```

### 问题 2: 启动超时

**症状**:
- 启动时间超过 5 分钟
- 日志停止更新

**排查步骤**:

```bash
# 查看系统资源
top
df -h

# 查看详细日志
tail -f /var/nexus-data/log/nexus.log
```

**解决方案**:

#### 解决方案 1: 内存不足

```bash
# 降低 JVM 内存配置
vi /opt/nexus/nexus/bin/nexus.vmoptions

# 修改为
-Xms1G
-Xmx1G
-XX:MaxDirectMemorySize=1G
```

#### 解决方案 2: 磁盘 I/O 慢

```bash
# 检查磁盘 I/O
iostat -x 1 10

# 考虑使用 SSD
# 或清理磁盘空间
```

### 问题 3: 崩溃自动退出

**症状**:
- 服务启动后自动退出
- 日志显示 OutOfMemoryError

**解决方案**:

```bash
# 1. 检查 JVM 内存设置
cat /opt/nexus/nexus/bin/nexus.vmoptions

# 2. 根据系统内存调整
# 4GB RAM 系统
-Xms1G
-Xmx1G

# 8GB RAM 系统
-Xms2G
-Xmx2G

# 3. 查看内存使用
free -h  # Linux
vm_stat  # macOS

# 4. 关闭其他应用释放内存
```

---

## 连接问题

### 问题 4: 无法访问 Web UI

**症状**:
- 浏览器无法打开 `http://localhost:8081`
- 连接超时或拒绝

**排查步骤**:

```bash
# 1. 检查服务是否运行
./scripts/status.sh

# 2. 检查端口监听
netstat -an | grep 8081
lsof -i :8081

# 3. 测试连接
curl -I http://localhost:8081

# 4. 检查防火墙
# macOS
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Linux (Ubuntu)
sudo ufw status

# Linux (CentOS)
sudo firewall-cmd --list-all
```

**解决方案**:

#### 解决方案 1: 服务未启动

```bash
./scripts/start.sh
```

#### 解决方案 2: 防火墙阻止

```bash
# Ubuntu
sudo ufw allow 8081/tcp

# CentOS
sudo firewall-cmd --add-port=8081/tcp --permanent
sudo firewall-cmd --reload

# macOS
# 系统偏好设置 → 安全性与隐私 → 防火墙 → 防火墙选项
```

#### 解决方案 3: 监听地址错误

```bash
# 检查配置
cat /opt/nexus/nexus/etc/nexus-default.properties

# 确保
application-host=0.0.0.0  # 监听所有网卡
```

### 问题 5: 远程无法访问

**症状**:
- 本地可以访问，远程无法访问
- 其他机器无法连接

**解决方案**:

```bash
# 1. 确认监听地址
netstat -an | grep 8081
# 应该看到 0.0.0.0:8081 而不是 127.0.0.1:8081

# 2. 检查网络可达性
ping <nexus-server-ip>

# 3. 检查云服务商安全组
# AWS: Security Groups
# 阿里云: 安全组规则
# 确保入站规则允许 8081 端口

# 4. 配置反向代理（推荐生产环境）
# 使用 Nginx 代理
```

---

## 性能问题

### 问题 6: 响应缓慢

**症状**:
- Web UI 加载慢
- Maven 下载依赖慢
- API 请求超时

**排查步骤**:

```bash
# 1. 检查系统资源
top
free -h
df -h

# 2. 查看 JVM 内存
jstat -gc <nexus-pid>

# 3. 查看请求日志
tail -f /var/nexus-data/log/request.log

# 4. 查看慢查询
grep "took.*ms" /var/nexus-data/log/nexus.log | sort -t= -k2 -n
```

**解决方案**:

#### 解决方案 1: 增加内存

```bash
vi /opt/nexus/nexus/bin/nexus.vmoptions

# 增加堆内存
-Xms4G
-Xmx4G
-XX:MaxDirectMemorySize=4G
```

#### 解决方案 2: 优化垃圾回收

```bash
# 添加到 nexus.vmoptions
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
```

#### 解决方案 3: 清理旧数据

```bash
# 1. 运行清理任务
# Web UI: System → Tasks → Compact blob store

# 2. 删除旧的 SNAPSHOT
# Web UI: Repository → Cleanup Policies
```

### 问题 7: 磁盘空间不足

**症状**:
- 上传失败
- 日志提示磁盘空间不足

**解决方案**:

```bash
# 1. 检查磁盘使用
df -h /var/nexus-data

# 2. 查看各部分占用
du -sh /var/nexus-data/*

# 3. 清理日志
rm -f /var/nexus-data/log/*.log.*
find /var/nexus-data/log -name "*.log" -mtime +7 -delete

# 4. 清理临时文件
rm -rf /var/nexus-data/tmp/*

# 5. 运行 Compact blob store 任务
# Web UI: System → Tasks

# 6. 考虑扩容或迁移到更大磁盘
```

---

## Maven 集成问题

### 问题 8: Maven 无法下载依赖

**症状**:
- `mvn install` 失败
- 提示无法从 Nexus 下载

**排查步骤**:

```bash
# 1. 测试 Nexus 连接
curl -I http://localhost:8081/repository/maven-public/

# 2. 检查 settings.xml
cat ~/.m2/settings.xml

# 3. 查看 Maven 详细输出
mvn -X dependency:resolve

# 4. 检查 Nexus 仓库状态
# Web UI: Repository → Repositories
```

**解决方案**:

#### 解决方案 1: 认证失败

```xml
<!-- ~/.m2/settings.xml -->
<servers>
  <server>
    <id>nexus-public</id>
    <username>admin</username>
    <password>正确的密码</password>
  </server>
</servers>
```

#### 解决方案 2: 镜像配置错误

```xml
<mirrors>
  <mirror>
    <id>nexus</id>
    <mirrorOf>central</mirrorOf>
    <url>http://localhost:8081/repository/maven-public/</url>
  </mirror>
</mirrors>
```

#### 解决方案 3: 代理仓库离线

```bash
# Web UI 检查
1. Repository → Repositories → maven-central
2. 确保 Status: Online
3. 点击 "Analyze" 测试连接
```

### 问题 9: 无法部署到 Nexus

**症状**:
- `mvn deploy` 失败
- 401 或 403 错误

**解决方案**:

#### 解决方案 1: 认证配置

```xml
<!-- settings.xml -->
<servers>
  <server>
    <id>nexus-releases</id>
    <username>admin</username>
    <password>your-password</password>
  </server>
  <server>
    <id>nexus-snapshots</id>
    <username>admin</username>
    <password>your-password</password>
  </server>
</servers>
```

```xml
<!-- pom.xml -->
<distributionManagement>
  <repository>
    <id>nexus-releases</id>  <!-- 必须与 settings.xml 中的 id 一致 -->
    <url>http://localhost:8081/repository/maven-releases/</url>
  </repository>
</distributionManagement>
```

#### 解决方案 2: 权限不足

```bash
# Web UI 检查
1. Security → Users → 检查用户权限
2. 确保有 nx-deployment 角色
```

#### 解决方案 3: 仓库策略限制

```bash
# Web UI 修改
1. Repository → Repositories → maven-releases
2. Deployment policy: Allow redeploy
```

### 问题 10: 依赖版本冲突

**症状**:
- 下载了错误版本的依赖
- 缓存的依赖版本不更新

**解决方案**:

```bash
# 1. 清除本地缓存
rm -rf ~/.m2/repository/*

# 2. 强制更新
mvn clean install -U

# 3. 清除 Nexus 缓存
# Web UI: 找到组件 → Delete component

# 4. 重建元数据
# Web UI: Repository → Repositories → Repair - Rebuild repository metadata
```

---

## 权限问题

### 问题 11: 忘记管理员密码

**解决方案**:

#### 方法 1: 重置密码（推荐）

```bash
# 1. 停止 Nexus
./scripts/stop.sh

# 2. 以管理员模式启动
cd /opt/nexus/nexus/bin
./nexus admin-change-password <新密码>

# 3. 正常启动
./scripts/start.sh
```

#### 方法 2: 删除数据库（慎用）

```bash
# 警告：会丢失所有用户和配置

# 1. 停止服务
./scripts/stop.sh

# 2. 删除数据库
rm -rf /var/nexus-data/db

# 3. 启动服务（会重新初始化）
./scripts/start.sh

# 4. 使用初始密码
cat /var/nexus-data/admin.password
```

### 问题 12: 匿名用户访问被拒绝

**解决方案**:

```bash
# Web UI 配置
1. Security → Anonymous Access
2. 勾选 "Allow anonymous users to access the server"
3. 保存

# 注意：生产环境建议禁用匿名访问
```

---

## 存储问题

### 问题 13: Blob Store 损坏

**症状**:
- 无法访问某些制品
- 日志显示 Blob Store 错误

**解决方案**:

```bash
# 1. 运行修复任务
# Web UI: System → Tasks
# 创建任务: Admin - Repair - Reconcile component database from blob store

# 2. 如果修复失败，从备份恢复
./scripts/stop.sh
# 恢复备份
./scripts/start.sh
```

### 问题 14: 数据库损坏

**症状**:
- 服务无法启动
- 日志显示数据库错误

**解决方案**:

```bash
# 1. 尝试修复
# Web UI: System → Tasks
# Admin - Repair - Rebuild repository browse

# 2. 从备份恢复
./scripts/stop.sh
rm -rf /var/nexus-data/db
tar -xzf backup/nexus-backup-latest.tar.gz -C /var
./scripts/start.sh

# 3. 如果无备份，重新索引
# 删除数据库，Nexus 会重建
```

---

## 其他问题

### 问题 15: 代理仓库无法连接远程

**症状**:
- maven-central 显示 offline
- 无法下载依赖

**解决方案**:

```bash
# 1. 检查网络连接
curl -I https://repo1.maven.org/maven2/

# 2. 配置代理（如果在代理后面）
# Web UI: System → HTTP
# HTTP proxy: proxy.example.com
# HTTP proxy port: 8080

# 3. 测试连接
# Repository → Repositories → maven-central → Analyze

# 4. 使用国内镜像（可选）
# 创建新的 proxy 仓库
# Remote storage: https://maven.aliyun.com/repository/public
```

### 问题 16: SSL 证书错误

**症状**:
- HTTPS 访问失败
- 证书验证错误

**解决方案**:

```bash
# 1. 信任自签名证书（测试环境）
# 浏览器：添加证书例外

# 2. 使用正式证书（生产环境）
# 从 Let's Encrypt 获取免费证书

# 3. Maven 信任证书
keytool -import -alias nexus \
  -file nexus.crt \
  -keystore $JAVA_HOME/jre/lib/security/cacerts \
  -storepass changeit
```

### 问题 17: 日志文件过大

**解决方案**:

```bash
# 1. 手动清理
find /var/nexus-data/log -name "*.log" -mtime +7 -delete

# 2. 配置日志轮转
# 编辑 /opt/nexus/nexus/etc/logback/logback.xml

# 3. 定时清理
# crontab
0 3 * * 0 find /var/nexus-data/log -name "*.log" -mtime +7 -delete
```

---

## 诊断工具

### 生成支持包

```bash
# Web UI: Support → Support ZIP
# 生成包含日志、配置、系统信息的压缩包
```

### 健康检查脚本

```bash
#!/bin/bash
# health-check.sh

echo "=== Nexus Health Check ==="

# 检查服务
echo "Service Status:"
./scripts/status.sh

# 检查磁盘
echo -e "\nDisk Usage:"
df -h /var/nexus-data

# 检查内存
echo -e "\nMemory Usage:"
free -h

# 检查日志错误
echo -e "\nRecent Errors:"
tail -100 /var/nexus-data/log/nexus.log | grep ERROR

# 检查连接
echo -e "\nHTTP Status:"
curl -I http://localhost:8081 2>&1 | head -1
```

---

## 获取帮助

如果以上方法无法解决您的问题：

1. **查看官方文档**
   - https://help.sonatype.com/repomanager3

2. **提交 Issue**
   - https://github.com/linqixin1003/nexus-installer/issues

3. **社区支持**
   - Sonatype Community: https://community.sonatype.com

4. **商业支持**
   - Sonatype 商业支持（付费）

---

**相关文档**:
- [安装指南](./installation.md) - 安装步骤
- [配置指南](./configuration.md) - 详细配置
- [使用指南](./usage.md) - 日常使用
