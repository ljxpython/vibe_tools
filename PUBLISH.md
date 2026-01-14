# 🚀 Vibe Env Kit 发布指南

## 📦 完整部署记录（2026-01-15）

### ✅ 部署成功记录

**包名**: `vibe-env-kit`
**版本**: `0.1.0`
**PyPI链接**: https://pypi.org/project/vibe-env-kit/0.1.0/
**状态**: ✅ 已成功发布并可正常使用

### 🔧 完整部署步骤

#### 步骤1：解决包名冲突

原始包名 `vibe-tools` 在PyPI上已被占用，需要重新命名：
- 搜索多个备选名称（devkit-cli, vibe-env-kit等）
- 最终确定使用 `vibe-env-kit` 作为新包名

#### 步骤2：更新项目配置

**更新的文件**：
- `pyproject.toml` - 更新包名、描述、URLs等
- `README.md` - 更新所有使用示例和文档
- `PUBLISH.md` - 更新发布指南

**关键配置变更**：
```toml
[project]
name = "vibe-env-kit"
description = "Vibe 环境配置工具包，一键安装开发环境、编程依赖和工具链"

[project.scripts]
vibe-env-kit = "vibe_tools.cli:main"
vibe-env = "vibe_tools.cli:main"

[project.urls]
Homepage = "https://github.com/vibe-tools/vibe-env-kit"
Documentation = "https://vibe-env-kit.readthedocs.io/"
Repository = "https://github.com/vibe-tools/vibe-env-kit.git"
"Bug Tracker" = "https://github.com/vibe-tools/vibe-env-kit/issues"
```

#### 步骤3：清理和重新构建

```bash
# 清理旧的构建文件
rm -rf dist/ build/

# 重新构建包
python -m build
```

**构建结果**：
- `vibe_env_kit-0.1.0-py3-none-any.whl` (32.6 KB)
- `vibe_env_kit-0.1.0.tar.gz` (74.0 KB)

**质量检查**：
```bash
twine check dist/*
# 结果: PASSED
```

#### 步骤4：发布到PyPI

**准备PyPI账户和令牌**：
1. PyPI账户: https://pypi.org/account/register/
2. API令牌创建: https://pypi.org/manage/account/token/
3. 令牌范围: "Entire account (all projects)"

**发布命令**：
```bash
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token
twine upload dist/*
```

**发布结果**：
```
Uploading vibe_env_kit-0.1.0-py3-none-any.whl ✓
Uploading vibe_env_kit-0.1.0.tar.gz ✓
View at: https://pypi.org/project/vibe-env-kit/0.1.0/
```

#### 步骤5：验证发布

**测试uvx零配置运行**：
```bash
uvx vibe-env-kit --help
```

**结果**：
- ✅ 依赖安装成功（13个包，118ms）
- ✅ 命令行界面正常工作
- ✅ 所有子命令可用（config, init, install, list, status, update）

**最终使用方式**：
```bash
# 完全零配置
uvx vibe-env-kit

# 或安装后使用
pip install vibe-env-kit
vibe-env-kit
```

---

## 🔧 PyPI 发布流程（供未来参考）

### 准备工作

1. **PyPI账户设置**
   - 访问: https://pypi.org/account/register/
   - 创建账户（免费）
   - 验证邮箱

2. **API令牌创建**
   - 访问: https://pypi.org/manage/account/token/
   - 点击 "Add API token"
   - 范围选择: "Entire account (all projects)"
   - 复制生成的令牌（只显示一次，妥善保存）

### 发布步骤

#### 步骤1：验证项目配置

确保 `pyproject.toml` 配置正确：
```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
name = "vibe-env-kit"
version = "0.1.0"  # 确保版本号更新
description = "包描述"
readme = "README.md"
license = {text = "MIT"}
requires-python = ">=3.8"
```

#### 步骤2：清理旧构建

```bash
# 清理旧的构建文件
rm -rf dist/ build/ *.egg-info

# Windows:
# del /s /q dist build
```

#### 步骤3：构建包

```bash
# 确保在虚拟环境中
source .venv/bin/activate

# 构建包
python -m build
```

**预期输出**：
```
Successfully built vibe_env_kit-X.X.X-py3-none-any.whl
Successfully built vibe_env_kit-X.X.X.tar.gz
```

#### 步骤4：质量检查

```bash
# 检查包质量
twine check dist/*
```

**预期输出**：
```
Checking dist/vibe_env_kit-X.X.X-py3-none-any.whl: PASSED
Checking dist/vibe_env_kit-X.X.X.tar.gz: PASSED
```

#### 步骤5：上传到PyPI

**方式A：使用环境变量（推荐）**
```bash
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token
twine upload dist/*
```

**方式B：使用配置文件**
```bash
echo "[pypi]" > ~/.pypirc
echo "username = __token__" >> ~/.pypirc
echo "password = your-pypi-token" >> ~/.pypirc
twine upload dist/*
```

**预期输出**：
```
Uploading vibe_env_kit-X.X.X-py3-none-any.whl ✓
Uploading vibe_env_kit-X.X.X.tar.gz ✓
View at: https://pypi.org/project/vibe-env-kit/X.X.X/
```

#### 步骤6：验证发布

```bash
# 清理本地环境
pip uninstall vibe-env-kit -y

# 从PyPI重新安装
pip install vibe-env-kit

# 测试uvx零配置运行
uvx vibe-env-kit --help

# 测试已安装的命令
vibe-env-kit status
```

#### 步骤7：更新版本（下次发布时）

如果需要发布新版本：
1. 更新 `pyproject.toml` 中的版本号
2. 更新 `README.md` 中的版本信息
3. 重复步骤2-6

### 测试发布流程

如果想要先测试发布，可以使用 TestPyPI：

```bash
# 发布到TestPyPI
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-pypi-token
twine upload --repository testpypi dist/*

# 从TestPyPI测试安装
pip install --index-url https://test.pypi.org/simple/ vibe-env-kit

# 测试运行
uvx --index-url https://test.pypi.org/simple/ vibe-env-kit --help
```

---

## 📋 当前发布状态

### 已发布版本
- **v0.1.0** (2026-01-15) - 初始发布
  - ✅ PyPI: https://pypi.org/project/vibe-env-kit/0.1.0/
  - ✅ uvx零配置运行正常
  - ✅ 所有核心功能可用

### 版本管理
- 当前版本: `0.1.0`
- 下一次发布建议: `0.1.1`（修复版本）或 `0.2.0`（功能版本）

---

## 🚨 重要提示

### 安全事项
1. **API令牌安全**
   - 不要在代码中硬编码令牌
   - 不要将令牌提交到版本控制系统
   - 定期更换API令牌

2. **版本管理**
   - 每次发布前更新版本号（遵循语义化版本）
   - 在CHANGELOG中记录变更内容
   - 确保版本号与tag一致

### 发布前检查清单
- [ ] 版本号已更新
- [ ] README.md 中的版本信息已更新
- [ ] CHANGELOG.md 已更新
- [ ] 所有测试通过
- [ ] 包质量检查通过
- [ ] 文档已更新
- [ ] 本地测试成功

### 故障排除

#### 问题1：上传失败 - 403 Forbidden
**原因**：API令牌权限不足或过期
**解决**：重新生成API令牌，确保选择"Entire account"

#### 问题2：上传失败 - 包名已被占用
**原因**：包名已被其他开发者注册
**解决**：选择另一个独特的包名，更新所有配置文件

#### 问题3：uvx运行失败
**原因**：包未正确发布到PyPI
**解决**：
1. 等待PyPI索引更新（通常1-5分钟）
2. 验证PyPI页面可访问
3. 清理uvx缓存: `uv cache clean`

---

## 📞 发布相关资源

### PyPI相关
- PyPI官网: https://pypi.org/
- 项目页面: https://pypi.org/project/vibe-env-kit/
- API令牌管理: https://pypi.org/manage/account/token/
- PyPI文档: https://packaging.python.org/en/latest/tutorials/packaging-projects/

### 工具和资源
- Twine文档: https://twine.readthedocs.io/
- 构建工具: https://build.pypa.io/
- uvx工具: https://github.com/astral-sh/uv

---

## ✅ 总结

**Vibe Env Kit** 已成功发布到PyPI，全球开发者都可以通过 `uvx vibe-env-kit` 零配置使用这个强大的开发环境配置工具！

**发布任务完成状态**：✅ 100% 完成

## ✅ 包构建完成

您的包已经成功构建：
- ✅ `vibe_tools-0.1.0-py3-none-any.whl` (31.9 kB)
- ✅ `vibe_tools-0.1.0.tar.gz` (37.6 kB)
- ✅ 通过了所有质量检查

## 🔧 PyPI 发布步骤

### 步骤1：创建 PyPI 账户和令牌

1. **访问 PyPI**: https://pypi.org/account/register/
2. **创建账户**（免费）
3. **创建 API 令牌**:
   - 访问: https://pypi.org/manage/account/token/
   - 点击 "Add API token"
   - 范围选择: "Entire account (all projects)"
   - 复制生成的令牌

### 步骤2：发布到 TestPyPI（推荐先测试）

```bash
# 方式A：使用环境变量
export TWINE_USERNAME=__token__
export TWINE_PASSWORD=your-real-pypi-token
twine upload --repository testpypi dist/*

# 方式B：使用配置文件
echo "[pypi]" > ~/.pypirc
echo "username = __token__" >> ~/.pypirc  
echo "password = your-real-pypi-token" >> ~/.pypirc
twine upload --repository testpypi dist/*
```

### 步骤3：测试 TestPyPI 安装

```bash
# 从 TestPyPI 安装测试
pip install --index-url https://test.pypi.org/simple/ vibe-env-kit

# 测试运行
python -m vibe_tools.cli
```

### 步骤4：发布到正式 PyPI

```bash
# 发布到正式 PyPI
twine upload dist/*
```

### 步骤5：验证正式发布

```bash
# 清理旧安装
pip uninstall vibe-env-kit -y

# 从正式 PyPI 安装
pip install vibe-env-kit

# 测试运行
vibe-env-kit --help
python -m vibe_tools.cli
```

## 🎯 最终目标：零配置使用

发布成功后，任何人都可以：

```bash
# 完全零配置！
uvx vibe-env-kit

# 或者使用 pipx
pipx vibe-env-kit

# 或者直接安装后运行
pip install vibe-env-kit
vibe-env-kit
```

## 📋 当前状态

- ✅ 包构建完成
- ✅ 质量检查通过
- ✅ 代码功能完整
- ⏳ 等待您的 PyPI 令牌和发布

## 🚨 重要提示

1. **API 令牌安全**：不要在代码中硬编码令牌
2. **版本管理**：每次发布前更新版本号
3. **测试先行**：先发 TestPyPI，确认无误后再发正式版

## 📞 如需帮助

如果您在发布过程中遇到任何问题：
1. 检查 PyPI 账户是否确认邮箱
2. 确保令牌权限正确
3. 查看是否有网络连接问题

准备就绪，等待您的 PyPI 令牌！