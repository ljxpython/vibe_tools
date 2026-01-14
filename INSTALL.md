# 🚀 Vibe Env Kit 安装指南

## 🎉 已发布到 PyPI！

**Vibe Env Kit** 现已成功发布到 PyPI，您可以零配置使用！

---

## 🎯 方法1：零配置使用（推荐）

**最简单的方式，无需预先安装：**

```bash
# 直接运行，uvx 会自动处理所有依赖
uvx vibe-env-kit
```

就这么简单！第一次运行时，uvx 会自动下载并安装所需的所有依赖。

---

## 📦 方法2：使用 pipx 安装（推荐用于日常使用）

**适合想要在本地保留工具的用户：**

```bash
# 1. 安装 pipx（如果还没有）
brew install pipx  # macOS
# 或: sudo apt install pipx  # Ubuntu

# 2. 使用 pipx 安装 vibe-env-kit
pipx install vibe-env-kit

# 3. 现在可以直接使用
vibe-env-kit
```

---

## 🔧 方法3：使用 pip 安装

**传统的安装方式：**

```bash
# 直接安装
pip install vibe-env-kit

# 运行工具
vibe-env-kit
```

---

## 💻 方法4：本地开发安装（适合贡献者）

**如果您想要修改代码或贡献到项目：**

```bash
# 1. 克隆仓库
git clone https://github.com/your-username/vibe-tools.git
cd vibe-tools

# 2. 创建虚拟环境
python3 -m venv .venv
source .venv/bin/activate  # Linux/Mac
# .venv\Scripts\activate  # Windows

# 3. 以可编辑模式安装
pip install -e .

# 4. 运行工具
vibe-env-kit
```

---

## 🔧 项目配置说明

### pyproject.toml 配置

确保您的 `pyproject.toml` 正确配置：

```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
name = "vibe-env-kit"
version = "0.1.0"
description = "Vibe 环境配置工具包，一键安装开发环境、编程依赖和工具链"
readme = "README.md"
license = {text = "MIT"}
requires-python = ">=3.8"
authors = [
    {name = "Vibe Tools Team", email = "team@vibe-tools.dev"},
]
keywords = ["cli", "development", "environment", "tools", "installer", "vibe", "setup", "env-kit"]
classifiers = [
    "Development Status :: 3 - Alpha",
    "Intended Audience :: Developers",
    "License :: OSI Approved :: MIT License",
    "Operating System :: OS Independent",
    "Programming Language :: Python :: 3",
    "Programming Language :: Python :: 3.8",
    "Programming Language :: Python :: 3.9",
    "Programming Language :: Python :: 3.10",
    "Programming Language :: Python :: 3.11",
    "Programming Language :: Python :: 3.12",
    "Topic :: Software Development :: Libraries :: Python Modules",
    "Topic :: System :: Systems Administration",
    "Topic :: Utilities",
]
dependencies = [
    "click>=8.0.0",
    "rich>=13.0.0",
    "toml>=0.10.2",
    "requests>=2.25.0",
    "packaging>=21.0",
    "typing-extensions>=4.0.0; python_version < '3.10'",
]

[project.optional-dependencies]
dev = [
    "pytest>=7.0.0",
    "pytest-cov>=4.0.0",
    "black>=22.0.0",
    "ruff>=0.1.0",
    "mypy>=1.0.0",
    "pre-commit>=2.20.0",
]

[project.urls]
Homepage = "https://github.com/vibe-tools/vibe-env-kit"
Documentation = "https://vibe-env-kit.readthedocs.io/"
Repository = "https://github.com/vibe-tools/vibe-env-kit.git"
"Bug Tracker" = "https://github.com/vibe-tools/vibe-env-kit/issues"

[project.scripts]
vibe-env-kit = "vibe_tools.cli:main"
vibe-env = "vibe_tools.cli:main"

[tool.hatch.build.targets.wheel]
packages = ["src/vibe_tools"]
```

---

## 🧪 测试安装

在任何新电脑上测试：

```bash
# 1. 测试 uvx 零配置
uvx vibe-env-kit --help

# 2. 测试 pipx 安装
pipx install vibe-env-kit
vibe-env-kit status

# 3. 测试 pip 安装
pip install vibe-env-kit
vibe-env-kit install uv
```

---

## 📋 使用示例

### 交互式使用

```bash
# 启动交互式菜单
uvx vibe-env-kit
```

### 命令行使用

```bash
# 显示帮助
uvx vibe-env-kit --help

# 安装开发工具
uvx vibe-env-kit install uv poetry git

# 查看系统状态
uvx vibe-env-kit status

# 更新工具链
uvx vibe-env-kit update

# 配置系统环境
uvx vibe-env-kit config

# 显示详细模式
uvx vibe-env-kit --verbose install uv

# 预览模式（不执行实际操作）
uvx vibe-env-kit --dry-run install docker
```

---

## 🚨 故障排除

### 问题1：uvx 命令未找到

**解决方案**：安装 uv
```bash
# macOS/Linux
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"
```

### 问题2：pipx 命令未找到

**解决方案**：安装 pipx
```bash
# macOS
brew install pipx

# Ubuntu/Debian
sudo apt install pipx

# 使用 pip 安装
pip install --user pipx
```

### 问题3：虚拟环境问题

**解决方案**：清理并重新创建
```bash
# 删除旧环境
rm -rf .venv

# 重新创建
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
```

### 问题4：权限问题

**解决方案**：使用 --user 标志
```bash
pip install --user vibe-env-kit
```

或使用虚拟环境（推荐）

---

## 📤 发布到 PyPI

如果您想发布新版本，请参考 [PUBLISH.md](PUBLISH.md) 了解详细的发布步骤。

---

## 🎉 开始使用

现在就可以开始使用 Vibe Env Kit 了！

```bash
# 零配置启动
uvx vibe-env-kit

# 或安装后使用
pip install vibe-env-kit
vibe-env-kit
```

**享受零配置的开发环境配置体验！** 🚀
