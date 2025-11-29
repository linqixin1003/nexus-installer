# Nexus Repository Manager 配置指南

本文档提供 Nexus Repository Manager 的详细配置说明和最佳实践。

## 📋 目录

- [初始化配置](#初始化配置)
- [仓库配置](#仓库配置)
- [用户和权限](#用户和权限)
- [安全配置](#安全配置)
- [性能优化](#性能优化)
- [最佳实践](#最佳实践)

---

## 初始化配置

### 首次登录设置

1. **访问 Web UI**:
   ```
   http://localhost:8081
   ```

2. **使用初始凭据登录**:
   - 用户名: `admin`
   - 密码: `cat /var/nexus-data/admin.password`

3. **完成设置向导**:
   - ✅ 修改管理员密码（设置强密码）
   - ✅ 配置匿名访问
     - **开发环境**: 可以启用（方便测试）
     - **生产环境**: 建议禁用（安全考虑）
   - ✅ 完成配置

4. **删除初始密码文件**:
   ```bash
   rm -f /var/nexus-data/admin.password
   ```

---

## 仓库配置

### 仓库类型说明

Nexus 支持三种类型的仓库：

1. **Hosted** (私有仓库)
   - 用途: 存储内部构建的制品
   - 示例: `maven-releases`, `maven-snapshots`

2. **Proxy** (代理仓库)
   - 用途: 代理远程仓库，缓存下载的制品
   - 示例: `maven-central`

3. **Group** (组仓库)
   - 用途: 组合多个仓库，提供统一访问入口
   - 示例: `maven-public`

### 默认 Maven 仓库

Nexus 默认创建了以下仓库：

| 仓库名称 | 类型 | 用途 |
|---------|------|------|
| `maven-central` | proxy | 代理 Maven Central |
| `maven-releases` | hosted | 存储 release 版本 |
| `maven-snapshots` | hosted | 存储 snapshot 版本 |
| `maven-public` | group | 组合上述仓库 |

### 创建私有 Hosted 仓库

#### 通过 Web UI 创建

1. 点击顶部 **⚙️ (设置)** 图标
2. 选择 **Repository** → **Repositories**
3. 点击 **Create repository**
4. 选择 **maven2 (hosted)**
5. 配置参数：

   ```yaml
   Name: maven-releases
   Version policy: Release
   Layout policy: Strict
   Deployment policy: Allow redeploy  # 或 Disable redeploy（生产推荐）
   ```

6. 点击 **Create repository**

#### 创建 Snapshot 仓库

重复上述步骤，但修改：

```yaml
Name: maven-snapshots
Version policy: Snapshot
Deployment policy: Allow redeploy
```

### 配置代理仓库

#### 配置 Maven Central 代理

1. 编辑 `maven-central` 仓库
2. 验证配置：

   ```yaml
   Remote storage: https://repo1.maven.org/maven2/
   Auto blocking enabled: Yes
   Maximum component age: 1440 (分钟)
   Maximum metadata age: 1440 (分钟)
   ```

3. 测试连接：点击 **Verify connection**

#### 添加阿里云镜像（可选，国内加速）

1. 创建新的 proxy 仓库
2. 配置：

   ```yaml
   Name: maven-aliyun
   Remote storage: https://maven.aliyun.com/repository/public
   ```

3. 将其添加到 `maven-public` 组仓库

### 配置组仓库

#### 编辑 maven-public 组仓库

1. 编辑 `maven-public` 仓库
2. 在 **Group** 部分添加成员仓库：

   ```
   成员仓库顺序（从上到下）:
   1. maven-releases     ← 先查找私有 release
   2. maven-snapshots    ← 再查找私有 snapshot
   3. maven-central      ← 最后查找 Maven Central
   4. maven-aliyun       ← (可选) 阿里云镜像
   ```

3. 保存配置

---

## 用户和权限

### 内置角色

Nexus 提供以下内置角色：

| 角色 | 权限 | 适用场景 |
|-----|------|---------|
| `nx-admin` | 完全管理权限 | 管理员 |
| `nx-anonymous` | 匿名访问权限 | 公开访问 |
| `nx-deployment` | 部署权限 | CI/CD 系统 |

### 创建开发者用户

1. 进入 **Security** → **Users**
2. 点击 **Create local user**
3. 配置用户信息：

   ```yaml
   ID: developer
   First name: Developer
   Last name: User
   Email: developer@example.com
   Password: (设置强密码)
   Status: Active
   Roles: 
     - nx-anonymous
     - nx-deployment (如果需要部署权限)
   ```

### 创建自定义角色

#### 只读角色

1. 进入 **Security** → **Roles**
2. 点击 **Create role**
3. 配置：

   ```yaml
   Role ID: maven-read-only
   Role name: Maven Read Only
   Privileges:
     - nx-repository-view-maven2-*-browse
     - nx-repository-view-maven2-*-read
   ```

#### 部署角色

```yaml
Role ID: maven-deployer
Role name: Maven Deployer
Privileges:
  - nx-repository-view-maven2-maven-releases-*
  - nx-repository-view-maven2-maven-snapshots-*
```

### 分配角色给用户

1. 编辑用户
2. 在 **Roles** 部分添加角色
3. 保存

---

## 安全配置

### 禁用匿名访问

**生产环境强烈推荐**

1. 进入 **Security** → **Anonymous Access**
2. 取消勾选 **Allow anonymous users to access the server**
3. 保存

### 配置 HTTPS（生产环境必需）

#### 生成 SSL 证书

```bash
# 生成自签名证书（测试用）
keytool -genkeypair -keystore keystore.jks -storepass password \
  -keypass password -alias nexus -keyalg RSA -keysize 2048 \
  -validity 365 -dname "CN=nexus.example.com, OU=IT, O=Company, L=City, ST=State, C=US"
```

#### 配置 Nexus 使用 HTTPS

编辑 `/opt/nexus/nexus/etc/nexus-default.properties`：

```properties
# HTTP 端口（可选，用于重定向到 HTTPS）
application-port=8081

# HTTPS 端口
application-port-ssl=8443

# SSL 配置
nexus-args=${jetty.etc}/jetty.xml,${jetty.etc}/jetty-https.xml,${jetty.etc}/jetty-requestlog.xml
ssl.etc=${karaf.data}/etc/ssl
```

### 配置密码策略

1. 进入 **Security** → **User account settings**
2. 配置密码要求：

   ```yaml
   最小长度: 8 字符
   必须包含: 大写字母、小写字母、数字、特殊字符
   密码过期: 90 天
   ```

### 启用内容类型验证

1. 进入 **Security** → **Content Selectors**
2. 创建内容选择器限制上传类型

### 配置 IP 白名单（可选）

通过防火墙或 Nginx 反向代理限制访问 IP：

```nginx
# Nginx 配置示例
location / {
    allow 192.168.1.0/24;
    allow 10.0.0.0/8;
    deny all;
    proxy_pass http://localhost:8081;
}
```

---

## 性能优化

### JVM 调优

编辑 `/opt/nexus/nexus/bin/nexus.vmoptions`：

```properties
# 根据系统内存调整
-Xms4G
-Xmx4G
-XX:MaxDirectMemorySize=4G

# 垃圾回收优化
-XX:+UseG1GC
-XX:+UnlockDiagnosticVMOptions
-XX:+UnlockExperimentalVMOptions
-XX:G1NewSizePercent=20
-XX:G1ReservePercent=20
-XX:MaxGCPauseMillis=200
-XX:G1HeapRegionSize=16m

# GC 日志
-XX:+PrintGCDetails
-XX:+PrintGCTimeStamps
-XX:+PrintGCDateStamps
-XX:+PrintTenuringDistribution
-XX:+PrintGCApplicationStoppedTime
```

### 配置 Blob Store

#### 创建文件系统 Blob Store

1. 进入 **Repository** → **Blob Stores**
2. 点击 **Create blob store**
3. 选择 **File**
4. 配置：

   ```yaml
   Name: maven-blobs
   Path: /var/nexus-data/blobs/maven-blobs
   ```

#### 使用 SSD 存储

```bash
# 将 blob store 移动到 SSD 分区
sudo mv /var/nexus-data/blobs /mnt/ssd/nexus-blobs
sudo ln -s /mnt/ssd/nexus-blobs /var/nexus-data/blobs
```

### 配置缓存策略

#### 代理仓库缓存

1. 编辑代理仓库
2. 配置缓存时间：

   ```yaml
   Maximum component age: 1440 分钟 (1天)
   Maximum metadata age: 1440 分钟 (1天)
   Negative cache enabled: Yes
   Negative cache TTL: 1440 分钟
   ```

### 定期清理任务

#### 配置清理策略

1. 进入 **Repository** → **Cleanup Policies**
2. 点击 **Create Cleanup Policy**
3. 配置：

   ```yaml
   Name: cleanup-old-snapshots
   Format: maven2
   Criteria:
     - Last downloaded: 30 days
     - Component age: 90 days
   ```

#### 关联到仓库

1. 编辑 `maven-snapshots` 仓库
2. 在 **Cleanup Policies** 选择创建的策略

#### 配置定时任务

1. 进入 **System** → **Tasks**
2. 创建 **Admin - Compact blob store** 任务
3. 设置每周执行一次

---

## 最佳实践

### 仓库命名规范

```
格式: <类型>-<用途>-<环境>

示例:
- maven-releases-prod      # 生产 release 仓库
- maven-snapshots-dev      # 开发 snapshot 仓库
- npm-hosted-internal      # 内部 npm 仓库
- docker-proxy-dockerhub   # Docker Hub 代理
```

### 版本策略

- **Release 仓库**: 
  - ✅ 禁止重复部署（`Disable redeploy`）
  - ✅ 版本不可变
  - ✅ 用于正式发布

- **Snapshot 仓库**:
  - ✅ 允许重复部署（`Allow redeploy`）
  - ✅ 用于开发测试
  - ✅ 定期清理旧版本

### 权限最小化原则

- 开发人员: 只读权限
- CI/CD 系统: 部署权限（特定仓库）
- 管理员: 完全权限
- 匿名用户: 生产环境禁用

### 备份策略

```bash
# 每日备份
0 2 * * * /path/to/nexus-installer/scripts/backup.sh

# 保留策略
- 每日备份: 保留 7 天
- 每周备份: 保留 4 周
- 每月备份: 保留 12 个月
```

### 监控指标

关键监控项：
- ✅ JVM 堆内存使用率
- ✅ 磁盘空间使用率
- ✅ HTTP 响应时间
- ✅ 请求错误率
- ✅ 代理仓库可用性

### 高可用部署（企业级）

```
                 ┌─────────────┐
                 │ Load Balancer│
                 └──────┬──────┘
                        │
         ┌──────────────┼──────────────┐
         │              │              │
    ┌────▼───┐    ┌────▼───┐    ┌────▼───┐
    │Nexus 1 │    │Nexus 2 │    │Nexus 3 │
    └────┬───┘    └────┬───┘    └────┬───┘
         │              │              │
         └──────────────┼──────────────┘
                        │
                  ┌─────▼─────┐
                  │  Shared   │
                  │  Storage  │
                  └───────────┘
```

### 容量规划

| 团队规模 | 推荐配置 |
|---------|---------|
| 10-50 人 | 4 核 CPU, 8GB RAM, 100GB 存储 |
| 50-200 人 | 8 核 CPU, 16GB RAM, 500GB 存储 |
| 200+ 人 | 16 核 CPU, 32GB RAM, 1TB+ 存储 |

---

## 下一步

配置完成后，建议：

1. 📖 阅读 [使用指南](./usage.md) - 学习日常操作
2. 🔧 配置 [Maven 客户端](../README.md#配置-maven-客户端)
3. 💾 测试 [备份恢复](../README.md#备份和恢复)
4. 📊 设置监控和告警

---

**相关文档**:
- [安装指南](./installation.md) - 安装步骤
- [使用指南](./usage.md) - 日常使用
- [故障排查](./troubleshooting.md) - 问题解决
