# Nexus Repository Manager 快速开始指南

本文档提供快速部署 Nexus Repository Manager 的步骤说明。

## 目录

1. [前置要求](#前置要求)
2. [快速安装](#快速安装)
3. [首次登录](#首次登录)
4. [配置 Maven 客户端](#配置-maven-客户端)
5. [验证安装](#验证安装)
6. [下一步](#下一步)

## 前置要求

在开始之前，请确保您的系统满足以下要求:

### 系统要求
- **操作系统**: macOS、Linux 或 Windows
- **Java**: JDK 8 或更高版本（推荐 JDK 11 或 17）
- **内存**: 至少 4GB 可用内存
- **磁盘空间**: 至少 10GB 可用空间
- **网络**: 能够访问 Maven Central (用于代理仓库)

### 检查环境

运行环境检查脚本:

```bash
cd /Users/conalin/Documents/game/Maven
./scripts/check-environment.sh
```

如果检查通过，您可以继续安装。如果有错误，请先解决相关问题。

## 快速安装

### 方式一: 自动安装（推荐）

```bash
# 1. 进入项目目录
cd /Users/conalin/Documents/game/Maven

# 2. 运行安装脚本
./scripts/install.sh

# 3. 启动服务
./scripts/start.sh

# 4. 检查状态
./scripts/status.sh
```

### 方式二: 手动安装

如果自动安装遇到问题，可以参考 [详细安装指南](./installation.md) 进行手动安装。

## 首次登录

### 1. 访问 Web UI

服务启动后，打开浏览器访问:

```
http://localhost:8081
```

**注意**: 首次启动可能需要 1-2 分钟才能访问 Web UI。

### 2. 获取初始密码

初始管理员密码存储在数据目录中:

```bash
cat /var/nexus-data/admin.password
```

### 3. 登录并修改密码

1. 使用用户名 `admin` 和上述密码登录
2. 系统会提示修改密码，请设置一个强密码
3. 选择是否启用匿名访问（生产环境建议禁用）
4. 完成初始化向导

### 4. 删除初始密码文件

修改密码后，建议删除初始密码文件:

```bash
rm -f /var/nexus-data/admin.password
```

## 配置 Maven 客户端

### 1. 复制配置模板

```bash
# 创建 Maven 配置目录
mkdir -p ~/.m2

# 复制配置模板
cp config/settings.xml ~/.m2/settings.xml
```

### 2. 修改密码

编辑 `~/.m2/settings.xml`，将所有 `your-password-here` 替换为您设置的 Nexus 密码:

```bash
# 使用您喜欢的编辑器
vi ~/.m2/settings.xml
# 或
nano ~/.m2/settings.xml
```

查找并替换以下行:

```xml
<password>your-password-here</password>
```

改为:

```xml
<password>您的实际密码</password>
```

### 3. 测试配置

创建一个测试 Maven 项目或使用现有项目:

```bash
# 清除本地缓存（可选）
rm -rf ~/.m2/repository/*

# 运行 Maven 构建
mvn clean install
```

您应该看到依赖从 Nexus 下载，而不是直接从 Maven Central。

## 验证安装

### 1. 检查服务状态

```bash
./scripts/status.sh
```

应该显示服务正在运行。

### 2. 验证 Web UI

访问 http://localhost:8081 并确认可以登录。

### 3. 验证仓库

在 Web UI 中:
1. 点击顶部的 ⚙️ (设置) 图标
2. 选择 "Repository" -> "Repositories"
3. 确认存在以下仓库:
   - `maven-central` (proxy)
   - `maven-releases` (hosted)
   - `maven-snapshots` (hosted)
   - `maven-public` (group)

### 4. 测试依赖下载

创建一个简单的 `pom.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <groupId>com.example</groupId>
    <artifactId>nexus-test</artifactId>
    <version>1.0-SNAPSHOT</version>
    
    <dependencies>
        <dependency>
            <groupId>junit</groupId>
            <artifactId>junit</artifactId>
            <version>4.13.2</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
```

运行:

```bash
mvn dependency:resolve
```

检查 Nexus Web UI 中的 "Browse" -> "maven-central"，应该可以看到下载的依赖。

## 下一步

恭喜！您已经成功安装并配置了 Nexus Repository Manager。

### 推荐操作

1. **配置系统服务**
   - 设置开机自启动
   - 参考 [实施计划](../.specify/specs/001-nexus-repository-setup/plan.md#阶段-7-配置系统服务)

2. **创建私有仓库**
   - 配置发布私有制品的仓库
   - 参考 [配置指南](./configuration.md)

3. **设置用户和权限**
   - 创建不同角色的用户
   - 配置访问控制
   - 参考 [用户管理](./usage.md#用户管理)

4. **配置备份策略**
   - 设置定期备份
   - 参考备份脚本: `./scripts/backup.sh`

5. **监控和维护**
   - 配置日志监控
   - 设置磁盘空间告警
   - 定期清理过期制品

### 学习资源

- [完整安装文档](./installation.md)
- [配置指南](./configuration.md)
- [使用指南](./usage.md)
- [故障排查](./troubleshooting.md)
- [实施计划](../.specify/specs/001-nexus-repository-setup/plan.md)
- [Nexus 官方文档](https://help.sonatype.com/repomanager3)

## 常见问题

### Q: 服务无法启动怎么办？

A: 检查以下几点:
1. Java 版本是否正确: `java -version`
2. 端口是否被占用: `lsof -i :8081`
3. 查看日志: `tail -100 /var/nexus-data/log/nexus.log`

### Q: 忘记管理员密码怎么办？

A: 参考 [故障排查指南](./troubleshooting.md#重置管理员密码)

### Q: Maven 无法从 Nexus 下载依赖？

A: 检查:
1. Nexus 服务是否运行: `./scripts/status.sh`
2. settings.xml 配置是否正确
3. 用户名密码是否正确
4. 网络连接是否正常: `curl -I http://localhost:8081`

### Q: 如何升级 Nexus 版本？

A: 
1. 备份数据: `./scripts/backup.sh`
2. 停止服务: `./scripts/stop.sh`
3. 下载新版本并解压到新目录
4. 更新符号链接
5. 启动服务: `./scripts/start.sh`

## 获取帮助

如果遇到问题:
1. 查看 [故障排查指南](./troubleshooting.md)
2. 检查日志文件: `/var/nexus-data/log/nexus.log`
3. 运行状态检查: `./scripts/status.sh`
4. 查看 [Nexus 官方文档](https://help.sonatype.com/repomanager3)

---

**下一篇**: [详细安装指南](./installation.md)
