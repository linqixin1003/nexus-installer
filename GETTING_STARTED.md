# 开始使用 - Nexus Repository Manager 项目

欢迎使用基于 GitHub Spec-Kit 规范的 Nexus Repository Manager 本地部署项目！

## 🎯 项目状态

✅ **项目初始化完成** - 使用 Spec-Kit 框架搭建  
✅ **项目章程已制定** - 核心原则和治理规则已定义  
✅ **功能规范已完成** - 详细的用户故事和需求已编写  
✅ **实施计划已制定** - 完整的技术方案和部署步骤已规划  
⏳ **待执行实施** - 准备开始实际部署

## 📂 项目结构

```
Maven/
├── .cursor/                    # Cursor AI 配置
│   └── commands/              # Spec-Kit 命令
├── .specify/                  # Spec-Kit 规范目录
│   ├── memory/
│   │   └── constitution.md    # ✅ 项目章程
│   ├── specs/
│   │   └── 001-nexus-repository-setup/
│   │       ├── spec.md       # ✅ 功能规范
│   │       └── plan.md       # ✅ 实施计划
│   ├── scripts/              # Spec-Kit 脚本
│   └── templates/            # Spec-Kit 模板
├── docs/                      # 项目文档
│   └── quick-start.md        # ✅ 快速开始指南
├── config/                    # 配置文件模板
│   └── settings.xml          # ✅ Maven 配置模板
├── scripts/                   # 自动化脚本
│   ├── check-environment.sh  # ✅ 环境检查
│   ├── install.sh            # ✅ 安装脚本
│   ├── start.sh              # ✅ 启动脚本
│   ├── stop.sh               # ✅ 停止脚本
│   ├── status.sh             # ✅ 状态检查
│   └── backup.sh             # ✅ 备份脚本
├── backup/                    # 备份目录
├── README.md                  # ✅ 项目说明
└── GETTING_STARTED.md        # ✅ 本文件
```

## 🚀 两种使用方式

### 方式一: 直接部署（快速开始）

如果您只想快速部署 Nexus Repository Manager，无需了解 Spec-Kit：

```bash
# 1. 检查环境
./scripts/check-environment.sh

# 2. 执行安装
./scripts/install.sh

# 3. 启动服务
./scripts/start.sh

# 4. 访问 Web UI
open http://localhost:8081
```

详细步骤请查看: [快速开始指南](./docs/quick-start.md)

### 方式二: 使用 Spec-Kit 工作流（推荐学习）

如果您想学习和使用 Spec-Kit 的完整工作流程：

#### 1. 了解已完成的工作

- **章程** (`.specify/memory/constitution.md`): 项目的核心原则
- **规范** (`.specify/specs/001-nexus-repository-setup/spec.md`): 8个用户故事，20个功能需求
- **计划** (`.specify/specs/001-nexus-repository-setup/plan.md`): 完整的技术实施方案

#### 2. 使用 Spec-Kit 命令（可选）

项目已配置 Cursor 命令，您可以在 Cursor IDE 中使用：

- `/speckit.tasks` - 生成任务分解
- `/speckit.implement` - 执行实施

或者直接查看规范文档，按照实施计划手动部署。

## 📖 核心文档

### 规范文档（Spec-Kit 标准）
1. **[项目章程](./.specify/memory/constitution.md)**
   - 简单性优先、安全性、可靠性、易用性、可维护性
   - 技术约束和开发工作流
   
2. **[功能规范](./.specify/specs/001-nexus-repository-setup/spec.md)**
   - 8 个优先级排序的用户故事
   - 20 个功能需求
   - 10 个成功标准
   
3. **[实施计划](./.specify/specs/001-nexus-repository-setup/plan.md)**
   - 8 个实施阶段
   - 详细的配置说明
   - 风险缓解措施

### 操作文档
4. **[README.md](./README.md)** - 项目概述和常用命令
5. **[快速开始指南](./docs/quick-start.md)** - 详细的部署步骤

## ⚡ 快速命令参考

```bash
# 环境检查
./scripts/check-environment.sh

# 服务管理
./scripts/install.sh           # 安装 Nexus
./scripts/start.sh             # 启动服务
./scripts/stop.sh              # 停止服务
./scripts/status.sh            # 检查状态

# 数据管理
./scripts/backup.sh            # 创建备份

# 配置 Maven
cp config/settings.xml ~/.m2/settings.xml
vi ~/.m2/settings.xml          # 修改密码

# 访问服务
open http://localhost:8081     # 打开 Web UI
cat /var/nexus-data/admin.password  # 获取初始密码
```

## 📋 下一步行动

### 立即开始（推荐）

1. **检查环境**
   ```bash
   ./scripts/check-environment.sh
   ```

2. **安装 Nexus**
   ```bash
   ./scripts/install.sh
   ```

3. **启动服务**
   ```bash
   ./scripts/start.sh
   ```

4. **首次登录**
   - 访问: http://localhost:8081
   - 用户名: `admin`
   - 密码: `cat /var/nexus-data/admin.password`

5. **配置 Maven**
   ```bash
   cp config/settings.xml ~/.m2/
   # 编辑 ~/.m2/settings.xml 修改密码
   ```

### 后续配置

- [ ] 修改管理员密码
- [ ] 配置用户和权限
- [ ] 创建私有仓库（如需要）
- [ ] 配置系统服务（开机自启）
- [ ] 设置备份策略
- [ ] 配置监控和告警

## 🔍 故障排查

如果遇到问题：

1. **查看日志**
   ```bash
   tail -f /var/nexus-data/log/nexus.log
   ```

2. **检查状态**
   ```bash
   ./scripts/status.sh
   ```

3. **常见问题**
   - Java 未安装: `brew install openjdk@11`
   - 端口被占用: `lsof -i :8081`
   - 内存不足: 调整 JVM 参数
   - 服务未启动: 查看日志文件

## 📚 学习资源

### 项目相关
- [项目章程](./.specify/memory/constitution.md)
- [功能规范](./.specify/specs/001-nexus-repository-setup/spec.md)
- [实施计划](./.specify/specs/001-nexus-repository-setup/plan.md)

### Spec-Kit 框架
- [GitHub Spec-Kit](https://github.com/github/spec-kit)
- [Spec-Driven Development 方法论](https://github.com/github/spec-kit/blob/main/spec-driven.md)

### Nexus 官方
- [Nexus Repository Manager 文档](https://help.sonatype.com/repomanager3)
- [Maven 官方文档](https://maven.apache.org/guides/)

## 💡 提示

- ✅ 所有脚本已设置执行权限
- ✅ 配置文件模板已准备好
- ✅ 文档已按 Spec-Kit 规范组织
- ⚠️ 首次启动需要 1-2 分钟
- ⚠️ 请在首次登录后立即修改密码
- ⚠️ 生产环境建议禁用匿名访问

## 🎓 关于 Spec-Kit

本项目使用 GitHub Spec-Kit 框架，这是一个基于规范驱动开发（Spec-Driven Development）的工具包。

**核心理念**：
- 先定义"做什么"（规范），再决定"怎么做"（实施）
- 使用 AI 辅助生成规范和实施计划
- 保持文档和代码的一致性

**项目结构**：
1. Constitution（章程）→ 项目原则
2. Specification（规范）→ 功能需求
3. Plan（计划）→ 技术方案
4. Tasks（任务）→ 执行步骤
5. Implementation（实施）→ 代码实现

## ❓ 常见问题

**Q: 我必须使用 Spec-Kit 吗？**  
A: 不必须。您可以直接使用脚本部署 Nexus，无需了解 Spec-Kit。规范文档可以作为参考。

**Q: Spec-Kit 命令如何使用？**  
A: 在 Cursor IDE 中，输入 `/speckit.` 即可看到可用命令。这些命令用于生成和管理规范文档。

**Q: 如何贡献或修改规范？**  
A: 编辑 `.specify/` 目录下的 Markdown 文件即可。遵循模板格式保持一致性。

---

**准备好了吗？** 运行 `./scripts/check-environment.sh` 开始吧！

**需要帮助？** 查看 [快速开始指南](./docs/quick-start.md) 或 [README.md](./README.md)
