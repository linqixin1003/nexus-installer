# nexus-installer

> 🚀 一键部署 Nexus Repository Manager 的自动化工具

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Spec-Kit](https://img.shields.io/badge/Spec--Kit-v0.0.22-blue)](https://github.com/github/spec-kit)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)](https://github.com/linqixin1003/nexus-installer)

基于 [GitHub Spec-Kit](https://github.com/github/spec-kit) 规范，提供完整的自动化脚本、详细的中文文档和生产级配置模板，**10 分钟内**完成 Nexus Repository Manager 部署。

## ✨ 特性

- 🚀 **一键安装** - 自动下载、配置、启动 Nexus
- 📦 **开箱即用** - 预配置的 Maven settings.xml 和仓库设置
- 🇨🇳 **中文文档** - 完整的中文安装和使用指南
- 🔧 **自动化脚本** - 环境检查、服务管理、备份恢复
- 📚 **规范驱动** - 基于 Spec-Kit 的标准化开发流程
- 🛡️ **生产就绪** - 安全配置、监控建议、故障排查
- 💾 **数据安全** - 完整的备份和恢复方案
- 🎯 **跨平台** - 支持 macOS 和 Linux

## 🚀 快速开始

### 前置要求

- macOS 操作系统（也支持 Linux 和 Windows）
- Java JDK 8 或更高版本
- 至少 4GB 可用内存
- 至少 10GB 可用磁盘空间

### 克隆项目

```bash
git clone https://github.com/linqixin1003/nexus-installer.git
cd nexus-installer
```

### 安装 Nexus

```bash
# 方式一：快速安装（推荐）
./scripts/install-now.sh

# 方式二：标准安装（包含环境检查）
./scripts/install.sh
```

**首次运行需要 sudo 权限**来创建系统目录（/opt/nexus 和 /var/nexus-data）。

### 启动服务

```bash
./scripts/start.sh
```

启动后等待 1-2 分钟，然后访问：

```
http://localhost:8081
```

### 获取初始密码

```bash
cat /var/nexus-data/admin.password
```

使用用户名 `admin` 和上述密码登录，**首次登录后请立即修改密码**。

## 📚 文档结构

### 规范文档
- [项目章程](./.specify/memory/constitution.md) - 项目的核心原则和治理规则
- [功能规范](./.specify/specs/001-nexus-repository-setup/spec.md) - 详细的功能需求和用户故事
- [实施计划](./.specify/specs/001-nexus-repository-setup/plan.md) - 完整的技术实施方案

### 操作文档
- [安装指南](./docs/installation.md) - 详细的安装步骤
- [配置指南](./docs/configuration.md) - 配置说明和最佳实践
- [使用指南](./docs/usage.md) - 日常使用和管理
- [故障排查](./docs/troubleshooting.md) - 常见问题和解决方案

### 配置文件
- [nexus.properties](./config/nexus.properties) - Nexus 主配置文件模板
- [nexus.vmoptions](./config/nexus.vmoptions) - JVM 参数配置模板
- [settings.xml](./config/settings.xml) - Maven 客户端配置模板
- [com.sonatype.nexus.plist](./config/com.sonatype.nexus.plist) - macOS 系统服务配置

### 自动化脚本
- [check-environment.sh](./scripts/check-environment.sh) - 环境检查脚本
- [install.sh](./scripts/install.sh) - 自动安装脚本
- [start.sh](./scripts/start.sh) - 启动服务脚本
- [stop.sh](./scripts/stop.sh) - 停止服务脚本
- [status.sh](./scripts/status.sh) - 状态检查脚本
- [backup.sh](./scripts/backup.sh) - 备份脚本
- [restore.sh](./scripts/restore.sh) - 恢复脚本

## ⚙️ 配置 Maven 客户端

### 1. 复制配置模板

```bash
mkdir -p ~/.m2
cp config/settings.xml ~/.m2/settings.xml
```

### 2. 修改密码

编辑 `~/.m2/settings.xml`，将所有 `your-password-here` 替换为您在 Nexus 中设置的密码。

### 3. 测试配置

在任意 Maven 项目中运行：

```bash
mvn clean install
```

依赖将从您的 Nexus 仓库下载，而不是直接从 Maven Central。

## 🔧 常用命令

### 服务管理

```bash
./scripts/start.sh              # 启动服务
./scripts/stop.sh               # 停止服务
./scripts/status.sh             # 查看状态
tail -f /var/nexus-data/log/nexus.log  # 查看日志
```

### 环境检查

```bash
./scripts/check-environment.sh  # 检查系统环境
```

### 备份和恢复

```bash
./scripts/backup.sh             # 创建备份
```

## 🎯 主要功能

### 1. 私有仓库
- 存储内部开发的 Maven 制品
- 支持 Release 和 Snapshot 版本
- 完整的版本管理和历史记录

### 2. 代理仓库
- 代理 Maven Central
- 本地缓存远程制品，加速下载
- 支持多个代理源

### 3. 组仓库
- 统一访问入口
- 组合多个仓库
- 简化 Maven 配置

### 4. Web 管理
- 图形化管理界面
- 制品浏览和搜索
- 用户和权限管理
- 系统监控和统计

## 🔐 安全配置

### 默认凭据
- **用户名**: `admin`
- **初始密码**: 存储在 `/var/nexus-data/admin.password`
- **重要**: 首次登录后必须修改密码！

### 权限管理
1. 禁用匿名访问（生产环境推荐）
2. 为不同用户创建不同角色
3. 实施最小权限原则
4. 定期审查用户权限

### 网络安全
- 使用 HTTPS（生产环境必须）
- 配置防火墙规则
- 限制访问 IP 范围
- 启用访问日志

## 📊 监控和维护

### 系统监控
```bash
# 检查服务状态
./scripts/status.sh

# 检查磁盘空间
df -h /var/nexus-data

# 检查内存使用
top -pid $(pgrep -f nexus)

# 查看日志
tail -f /var/nexus-data/log/nexus.log
```

### 定期维护
- 每周检查日志文件大小
- 每月执行数据库压缩
- 每月清理未使用的制品
- 每周执行备份
- 定期更新 Nexus 版本

## 🐛 故障排查

### 服务无法启动

```bash
# 检查 Java 是否安装
java -version

# 检查端口是否被占用
lsof -i :8081

# 查看详细日志
tail -100 /var/nexus-data/log/nexus.log
```

### Maven 无法连接 Nexus

```bash
# 测试 Nexus 是否可访问
curl -I http://localhost:8081

# 检查 settings.xml 配置
cat ~/.m2/settings.xml

# 清除本地缓存重试
rm -rf ~/.m2/repository/*
mvn clean install
```

### 忘记管理员密码

如果初始密码文件已删除，需要重置密码。详见文档。

### 更多问题

查看 [完整故障排查指南](./docs/troubleshooting.md) 或提交 [Issue](https://github.com/linqixin1003/nexus-installer/issues)。

## 📖 参考资源

### 官方文档
- [Nexus Repository Manager 官方文档](https://help.sonatype.com/repomanager3)
- [Maven 官方文档](https://maven.apache.org/guides/)
- [GitHub Spec-Kit](https://github.com/github/spec-kit)

### 相关链接
- [Nexus 下载页面](https://www.sonatype.com/products/nexus-repository)
- [Maven Central](https://central.sonatype.com/)
- [OpenJDK](https://openjdk.org/)

## 🤝 贡献

欢迎贡献代码、报告问题或提出改进建议！

### 如何贡献

1. Fork 本仓库
2. 创建您的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交您的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启一个 Pull Request

### 报告问题

如果您发现 bug 或有功能建议，请[提交 Issue](https://github.com/linqixin1003/nexus-installer/issues)。

## 📄 许可证

本项目基于 [MIT License](LICENSE) 开源。

## ⭐ Star History

如果这个项目对您有帮助，请给它一个 Star ⭐

## 📮 联系方式

- GitHub: [@linqixin1003](https://github.com/linqixin1003)
- 项目主页: [nexus-installer](https://github.com/linqixin1003/nexus-installer)
- 问题反馈: [Issues](https://github.com/linqixin1003/nexus-installer/issues)

## 🙏 致谢

- [Sonatype Nexus](https://www.sonatype.com/products/nexus-repository) - 优秀的仓库管理器
- [GitHub Spec-Kit](https://github.com/github/spec-kit) - 规范驱动开发框架
- 所有贡献者和使用者

---

**版本**: 1.0.0  
**最后更新**: 2025-11-29  
**维护者**: [@linqixin1003](https://github.com/linqixin1003)
