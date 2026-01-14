# 🚀 Vibe Env Kit 一键部署指南

> "从代码到PyPI，一条命令完成全部部署流程" - 自动化部署解决方案

## 📋 目录

- [🎯 功能概述](#功能概述)
- [⚙️ 快速开始](#快速开始)
- [🔧 配置说明](#配置说明)
- [📖 使用指南](#使用指南)
- [🎮 实际使用示例](#实际使用示例)
- [🚨 常见问题](#常见问题)
- [🛡️ 安全注意事项](#安全注意事项)

---

## 🎯 功能概述

### 自动化部署流程

`deploy.sh` 脚本自动完成以下步骤：

1. **环境检查** - 验证必需工具和依赖
2. **版本管理** - 自动更新版本号（可选）
3. **代码清理** - 清理旧的构建文件
4. **测试运行** - 执行测试套件（可跳过）
5. **包构建** - 使用 hatchling 构建wheel和源码包
6. **质量检查** - 使用twine验证包质量
7. **PyPI发布** - 上传到PyPI
8. **发布验证** - 验证包可安装性和uvx可运行性
9. **报告生成** - 生成详细的部署报告

### 核心特性

- ✅ **一键部署** - 单条命令完成全部流程
- ✅ **安全可靠** - 环境变量管理敏感信息
- ✅ **预演模式** - 支持dry-run测试
- ✅ **智能检测** - 自动检查环境和依赖
- ✅ **错误处理** - 遇到错误自动停止并报告
- ✅ **详细日志** - 彩色输出，步骤清晰
- ✅ **版本管理** - 支持自动版本升级
- ✅ **质量保证** - 自动执行质量检查

---

## ⚙️ 快速开始

### 前置要求

#### 1. 必需工具

```bash
# 检查是否已安装
python3 --version
pip --version
twine --version

# 如果未安装，请安装：
pip install build twine
```

#### 2. PyPI API 令牌

```bash
# 访问 PyPI 创建API令牌
# https://pypi.org/manage/account/token/

# 选择：Entire account (all projects)
# 复制生成的令牌
```

#### 3. 配置环境变量

```bash
# 方式1：临时设置（推荐用于测试）
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token

# 方式2：添加到 ~/.bashrc 或 ~/.zshrc（永久）
echo 'export TWINE_USERNAME=__token__' >> ~/.bashrc
echo 'export TWINE_PASSWORD=your-pypi-token' >> ~/.bashrc
source ~/.bashrc
```

### 基本使用

```bash
# 1. 给脚本添加执行权限（首次使用）
chmod +x deploy.sh

# 2. 标准部署
./deploy.sh
```

就这么简单！脚本会自动处理所有步骤。

---

## 🔧 配置说明

### 配置文件（可选）

创建自定义配置：

```bash
# 复制示例配置
cp deploy.config.example .deploy.config

# 根据需要修改
vim .deploy.config
```

### 环境变量

| 变量名 | 说明 | 是否必需 |
|--------|------|----------|
| `TWINE_USERNAME` | PyPI用户名（通常是 `__token__`） | ✅ 是 |
| `TWINE_PASSWORD` | PyPI API令牌 | ✅ 是 |
| `VIRTUAL_ENV` | 虚拟环境路径（自动检测） | ❌ 否 |

### 命令行参数

| 参数 | 说明 | 示例 |
|------|------|------|
| `--dry-run` | 预演模式，不实际发布 | `./deploy.sh --dry-run` |
| `--skip-tests` | 跳过测试 | `./deploy.sh --skip-tests` |
| `--version X.X.X` | 指定新版本号 | `./deploy.sh --version 0.2.0` |
| `--help` | 显示帮助信息 | `./deploy.sh --help` |

---

## 📖 使用指南

### 标准部署流程

#### 步骤1：准备代码

```bash
# 确保在项目根目录
cd /path/to/vibe-env-kit

# 检查当前状态
git status
git pull origin main
```

#### 步骤2：配置环境

```bash
# 设置PyPI凭据
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token
```

#### 步骤3：执行部署

```bash
# 运行部署脚本
./deploy.sh
```

脚本会自动：
- 检查环境
- 更新版本（如需要）
- 清理构建文件
- 运行测试
- 构建包
- 检查质量
- 发布到PyPI
- 验证发布
- 生成报告

### 版本升级部署

```bash
# 升级到新版本（自动更新版本号）
./deploy.sh --version 0.2.0
```

这会自动：
1. 更新 `pyproject.toml` 中的版本号
2. 更新 `CHANGELOG.md`（如果存在）
3. 执行完整部署流程

### 预演模式（测试）

```bash
# 预演模式 - 不实际发布
./deploy.sh --dry-run
```

适用于：
- 测试部署流程
- 验证环境和配置
- 检查版本号和构建文件

### 跳过测试（快速部署）

```bash
# 跳过测试（仅用于紧急发布）
./deploy.sh --skip-tests
```

**注意**：不推荐跳过测试，确保代码质量。

---

## 🎮 实际使用示例

### 示例1：首次发布

```bash
# 1. 配置PyPI令牌
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=pypi-xxxxx

# 2. 运行部署
./deploy.sh

# 3. 验证发布
uvx vibe-env-kit --version
```

### 示例2：修复版本发布

```bash
# 1. 修复bug后
git add .
git commit -m "Fix critical bug in version 0.1.0"
git push

# 2. 发布修复版本
./deploy.sh --version 0.1.1

# 3. 验证
uvx vibe-env-kit --version  # 应显示 0.1.1
```

### 示例3：功能版本发布

```bash
# 1. 开发新功能
git add .
git commit -m "Add new feature: auto-detection"
git push

# 2. 发布功能版本
./deploy.sh --version 0.2.0

# 3. 验证新功能
uvx vibe-env-kit install uv
```

### 示例4：预演版本升级

```bash
# 先预演，不实际发布
./deploy.sh --dry-run --version 0.3.0

# 检查预演输出，确认无误后
./deploy.sh --version 0.3.0
```

### 示例5：紧急修复发布

```bash
# 紧急情况：快速发布修复版本
./deploy.sh --version 0.1.2 --skip-tests

# ⚠️ 注意：仅用于紧急情况，跳过测试
```

---

## 🚨 常见问题

### Q1: 部署失败：命令未找到

**问题**：
```
python3: command not found
```

**解决**：
```bash
# 安装必需工具
brew install python3  # macOS
sudo apt install python3  # Ubuntu

# 安装构建工具
pip install build twine
```

### Q2: 部署失败：未配置TWINE_PASSWORD

**问题**：
```
未检测到TWINE_USERNAME或TWINE_PASSWORD环境变量
```

**解决**：
```bash
# 设置环境变量
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token

# 重新运行部署
./deploy.sh
```

### Q3: 发布失败：403 Forbidden

**问题**：
```
ERROR: HTTPError: 403 Forbidden from https://upload.pypi.org/legacy/
```

**解决**：
```bash
# 检查API令牌
# 1. 确保令牌有效
# 2. 确保选择 "Entire account" 权限
# 3. 重新生成令牌

# 重新设置环境变量
export TWINE_PASSWORD=new-pypi-token
./deploy.sh
```

### Q4: 发布失败：包名已被占用

**问题**：
```
File already exists: https://pypi.org/project/vibe-env-kit/
```

**解决**：
```bash
# 更新版本号
./deploy.sh --version 0.2.0

# PyPI不允许覆盖已发布的版本，必须使用新版本号
```

### Q5: 测试失败

**问题**：
```
测试失败：某些测试用例未通过
```

**解决**：
```bash
# 1. 先手动修复测试
pytest tests/ -v

# 2. 确保所有测试通过后再部署

# 3. 如果确认可以忽略测试
./deploy.sh --skip-tests  # ⚠️ 不推荐
```

### Q6: uvx验证失败

**问题**：
```
uvx验证失败，请检查
```

**解决**：
```bash
# 1. 安装uvx
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. 清理uvx缓存
uv cache clean

# 3. 重新验证
uvx vibe-env-kit --version
```

---

## 🛡️ 安全注意事项

### API令牌安全

#### ❌ 不推荐做法

```bash
# 不要在脚本中硬编码令牌
export TWINE_PASSWORD=your-token-hardcoded-in-script

# 不要提交令牌到版本控制
git add .deploy.config  # 如果配置文件包含令牌
```

#### ✅ 推荐做法

```bash
# 使用环境变量
export TWINE_PASSWORD=your-token

# 或使用交互式输入（脚本会提示）
./deploy.sh
```

### 配置文件安全

```bash
# 添加敏感文件到 .gitignore
echo ".deploy.config" >> .gitignore
echo "deploy-report-*.txt" >> .gitignore
echo "*.token" >> .gitignore

# 确保不会意外提交敏感信息
git status
```

### 发布前检查清单

- [ ] 已设置TWINE_USERNAME和TWINE_PASSWORD环境变量
- [ ] API令牌权限为 "Entire account"
- [ ] 版本号已更新（如需要）
- [ ] CHANGELOG已更新（如需要）
- [ ] 所有测试通过
- [ ] 敏感信息未提交到版本控制
- [ ] 脚本有执行权限：`chmod +x deploy.sh`

---

## 📊 部署报告

每次部署后，脚本会生成详细报告：

```
========================================
Vibe Env Kit 部署报告
========================================

部署时间: 2026-01-15 14:30:45
版本: 0.1.0
包名: vibe-env-kit
PyPI链接: https://pypi.org/project/vibe-env-kit/0.1.0/

部署信息:
- 模式: 正式
- 跳过测试: false
- 虚拟环境: /path/to/.venv

构建文件:
-rw-r--r--  1 user  group  32645 Jan 15 14:30 dist/vibe_env_kit-0.1.0-py3-none-any.whl
-rw-r--r--  1 user  group  60541 Jan 15 14:30 dist/vibe_env_kit-0.1.0.tar.gz

部署状态: 成功
========================================
```

报告文件保存为：`deploy-report-YYYYMMDD-HHMMSS.txt`

---

## 🎯 最佳实践

### 1. 版本管理

```bash
# 遵循语义化版本：MAJOR.MINOR.PATCH
# - MAJOR: 不兼容的API更改
# - MINOR: 向后兼容的功能新增
# - PATCH: 向后兼容的bug修复

./deploy.sh --version 0.2.0  # 功能新增
./deploy.sh --version 0.2.1  # bug修复
./deploy.sh --version 1.0.0  # 重大更改
```

### 2. 发布前测试

```bash
# 1. 预演模式
./deploy.sh --dry-run --version 0.2.0

# 2. 检查预演输出
# 确认版本号、构建文件等

# 3. 正式发布
./deploy.sh --version 0.2.0
```

### 3. Git标签管理

```bash
# 发布后创建Git标签
git tag -a v0.2.0 -m "Release version 0.2.0"
git push origin v0.2.0

# 便于版本追踪和回滚
```

### 4. 自动化集成

可以集成到CI/CD流程：

```yaml
# GitHub Actions 示例
name: Release to PyPI
on:
  push:
    tags:
      - 'v*'
jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Set up Python
        uses: actions/setup-python@v2
        with:
          python-version: '3.8'
      - name: Deploy
        env:
          TWINE_USERNAME: __token__
          TWINE_PASSWORD: ${{ secrets.PYPI_API_TOKEN }}
        run: ./deploy.sh
```

---

## 🚀 高级用法

### 自定义构建选项

编辑 `deploy.sh` 中的配置部分：

```bash
# 修改构建工具
BUILD_TOOL="setuptools"  # 或 "hatchling"

# 修改PyPI等待时间
PYPI_WAIT_TIME=120  # 秒
```

### 集成通知系统

```bash
# 在脚本末尾添加通知逻辑
if [ "$DEPLOY_SUCCESS" = true ]; then
    curl -X POST $SLACK_WEBHOOK_URL -d '{"text":"✅ Vibe Env Kit 部署成功！"}'
fi
```

### 多环境部署

```bash
# 测试环境
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=$TEST_PYPI_TOKEN
./deploy.sh

# 生产环境
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=$PROD_PYPI_TOKEN
./deploy.sh
```

---

## 📞 获取帮助

如果遇到问题：

1. **查看脚本帮助**：`./deploy.sh --help`
2. **检查部署报告**：`deploy-report-*.txt`
3. **查看PyPI文档**：https://twine.readthedocs.io/
4. **创建GitHub Issue**：https://github.com/vibe-tools/vibe-env-kit/issues

---

## 🎉 开始使用

现在您可以使用一键部署脚本了！

```bash
# 1. 配置环境变量
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token

# 2. 运行部署
./deploy.sh

# 3. 等待完成，查看报告
cat deploy-report-*.txt
```

**享受一键部署的便利！** 🚀
