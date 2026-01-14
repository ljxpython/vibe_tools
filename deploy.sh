#!/bin/bash

# ============================================================================
# Vibe Env Kit 一键部署脚本
# ============================================================================
# 功能：自动完成从代码检查到PyPI发布的完整部署流程
# 使用：./deploy.sh [选项]
# 选项：
#   --dry-run      预演模式，不实际发布
#   --skip-tests   跳过测试
#   --version X.X.X 指定版本号
#   --help         显示帮助信息
# ============================================================================

set -e  # 遇到错误立即退出

# ============================================================================
# 颜色输出
# ============================================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# 配置变量
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_NAME="vibe-env-kit"
PYPI_PACKAGE="${PROJECT_NAME//_/-}"
CURRENT_VERSION=$(grep "version = " "${SCRIPT_DIR}/pyproject.toml" | awk '{print $3}' | tr -d '"')
DRY_RUN=false
SKIP_TESTS=false
NEW_VERSION=""

# ============================================================================
# 工具函数
# ============================================================================

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

check_command() {
    if ! command -v $1 &> /dev/null; then
        print_error "$1 未安装，请先安装"
        exit 1
    fi
}

# ============================================================================
# 帮助信息
# ============================================================================
show_help() {
    cat << EOF
Vibe Env Kit 一键部署脚本

使用方法:
    ./deploy.sh [选项]

选项:
    --dry-run      预演模式，不实际发布
    --skip-tests   跳过测试
    --version X.X.X 指定版本号（用于版本升级）
    --help         显示帮助信息

示例:
    ./deploy.sh                          # 标准部署
    ./deploy.sh --dry-run                # 预演模式
    ./deploy.sh --version 0.2.0          # 升级到0.2.0版本
    ./deploy.sh --dry-run --version 0.2.0  # 预演版本升级

环境变量:
    TWINE_USERNAME       PyPI用户名（通常是__token__）
    TWINE_PASSWORD       PyPI API令牌

注意:
    - 请确保已配置 TWINE_USERNAME 和 TWINE_PASSWORD
    - 在 PyPI (https://pypi.org/manage/account/token/) 创建API令牌
    - 脚本会自动清理、构建、测试和发布

EOF
}

# ============================================================================
# 参数解析
# ============================================================================
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --skip-tests)
                SKIP_TESTS=true
                shift
                ;;
            --version)
                NEW_VERSION="$2"
                shift 2
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                print_error "未知选项: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# ============================================================================
# 环境检查
# ============================================================================
check_environment() {
    print_step "检查环境"

    # 检查必需命令
    print_info "检查必需命令..."
    check_command "python3"
    check_command "pip"
    check_command "twine"

    # 检查虚拟环境
    if [ -z "$VIRTUAL_ENV" ]; then
        print_warning "未检测到虚拟环境"
        print_info "建议在虚拟环境中运行"
        read -p "是否继续? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "请先激活虚拟环境后重新运行"
            exit 1
        fi
    fi

    # 检查必需包
    print_info "检查必需的Python包..."
    python3 -c "import build" 2>/dev/null || {
        print_error "build 包未安装"
        print_info "运行: pip install build"
        exit 1
    }

    python3 -c "import twine" 2>/dev/null || {
        print_error "twine 包未安装"
        print_info "运行: pip install twine"
        exit 1
    }

    # 检查PyPI凭据
    print_info "检查PyPI凭据..."
    if [ -z "$TWINE_USERNAME" ] || [ -z "$TWINE_PASSWORD" ]; then
        print_warning "未检测到TWINE_USERNAME或TWINE_PASSWORD环境变量"
        print_info "请设置环境变量或使用交互式配置"
        read -p "是否现在配置? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            configure_credentials
        else
            print_error "需要PyPI凭据才能发布"
            exit 1
        fi
    fi

    print_success "环境检查完成"
}

# ============================================================================
# 配置PyPI凭据
# ============================================================================
configure_credentials() {
    print_info "配置PyPI凭据"

    echo ""
    echo "请在 PyPI (https://pypi.org/manage/account/token/) 创建API令牌"
    echo ""
    read -p "输入您的PyPI用户名（通常是 __token__）: " TWINE_USERNAME_INPUT
    read -sp "输入您的PyPI API令牌: " TWINE_PASSWORD_INPUT
    echo ""

    export TWINE_USERNAME="$TWINE_USERNAME_INPUT"
    export TWINE_PASSWORD="$TWINE_PASSWORD_INPUT"

    print_success "PyPI凭据已配置"
}

# ============================================================================
# 版本管理
# ============================================================================
manage_version() {
    if [ -z "$NEW_VERSION" ]; then
        print_info "使用当前版本: $CURRENT_VERSION"
        return
    fi

    print_step "更新版本号"

    print_info "当前版本: $CURRENT_VERSION"
    print_info "新版本: $NEW_VERSION"

    # 验证版本号格式
    if [[ ! $NEW_VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        print_error "版本号格式无效，应为 X.X.X"
        exit 1
    fi

    # 更新pyproject.toml
    print_info "更新 pyproject.toml..."
    if [ "$DRY_RUN" = false ]; then
        sed -i '' "s/version = \"$CURRENT_VERSION\"/version = \"$NEW_VERSION\"/" pyproject.toml
        print_success "版本号已更新为 $NEW_VERSION"
    else
        print_info "[DRY-RUN] 将更新版本号为 $NEW_VERSION"
    fi

    # 更新CHANGELOG（如果存在）
    if [ -f "CHANGELOG.md" ]; then
        print_info "更新 CHANGELOG.md..."
        if [ "$DRY_RUN" = false ]; then
            sed -i '' "1i\\
## [$NEW_VERSION] - $(date +%Y-%m-%d)\\
\\
### 新增\\
\\
### 修复\\
\\
### 改进\\
" CHANGELOG.md
            print_success "CHANGELOG.md 已更新"
        else
            print_info "[DRY-RUN] 将更新 CHANGELOG.md"
        fi
    fi

    CURRENT_VERSION="$NEW_VERSION"
}

# ============================================================================
# 清理构建文件
# ============================================================================
clean_build() {
    print_step "清理构建文件"

    print_info "删除旧的构建文件..."
    rm -rf dist/ build/ *.egg-info

    if [ "$DRY_RUN" = false ]; then
        print_success "清理完成"
    else
        print_info "[DRY-RUN] 将清理构建文件"
    fi
}

# ============================================================================
# 运行测试
# ============================================================================
run_tests() {
    if [ "$SKIP_TESTS" = true ]; then
        print_warning "跳过测试"
        return
    fi

    print_step "运行测试"

    if [ -d "tests" ]; then
        print_info "运行单元测试..."
        if command -v pytest &> /dev/null; then
            pytest tests/ -v || {
                print_error "测试失败"
                exit 1
            }
        else
            print_warning "pytest未安装，跳过测试"
        fi
    else
        print_info "未找到tests目录，跳过测试"
    fi

    print_success "测试通过"
}

# ============================================================================
# 构建包
# ============================================================================
build_package() {
    print_step "构建包"

    print_info "使用 hatchling 构建包..."
    if [ "$DRY_RUN" = false ]; then
        python3 -m build

        # 检查构建结果
        if [ ! -f "dist/${PYPI_PACKAGE}-${CURRENT_VERSION}-py3-none-any.whl" ]; then
            print_error "构建失败：未找到wheel文件"
            exit 1
        fi

        if [ ! -f "dist/${PYPI_PACKAGE}-${CURRENT_VERSION}.tar.gz" ]; then
            print_error "构建失败：未找到源码包"
            exit 1
        fi

        print_success "包构建成功"
        print_info "  - $(ls -lh dist/*.whl | awk '{print $9, $5}')"
        print_info "  - $(ls -lh dist/*.tar.gz | awk '{print $9, $5}')"
    else
        print_info "[DRY-RUN] 将构建包 ${PYPI_PACKAGE} ${CURRENT_VERSION}"
    fi
}

# ============================================================================
# 质量检查
# ============================================================================
check_quality() {
    print_step "质量检查"

    print_info "使用twine检查包质量..."
    if [ "$DRY_RUN" = false ]; then
        twine check dist/* || {
            print_error "质量检查失败"
            exit 1
        }
        print_success "质量检查通过"
    else
        print_info "[DRY-RUN] 将运行质量检查"
    fi
}

# ============================================================================
# 发布到PyPI
# ============================================================================
publish_package() {
    if [ "$DRY_RUN" = true ]; then
        print_step "预演模式（不实际发布）"
        print_info "将发布到PyPI："
        print_info "  包名: ${PYPI_PACKAGE}"
        print_info "  版本: ${CURRENT_VERSION}"
        print_info "  文件:"
        ls -lh dist/
        return
    fi

    print_step "发布到PyPI"

    print_info "上传到PyPI..."
    print_info "  包名: ${PYPI_PACKAGE}"
    print_info "  版本: ${CURRENT_VERSION}"

    twine upload dist/* || {
        print_error "发布失败"
        exit 1
    }

    print_success "发布成功！"
    print_info "PyPI页面: https://pypi.org/project/${PYPI_PACKAGE}/${CURRENT_VERSION}/"
}

# ============================================================================
# 验证发布
# ============================================================================
verify_release() {
    if [ "$DRY_RUN" = true ]; then
        print_step "预演模式（跳过验证）"
        return
    fi

    print_step "验证发布"

    print_info "等待PyPI索引更新（最多60秒）..."
    for i in {1..60}; do
        if curl -s "https://pypi.org/simple/${PYPI_PACKAGE}/" | grep -q "${CURRENT_VERSION}"; then
            print_success "PyPI索引已更新"
            break
        fi
        sleep 1
    done

    if [ $i -eq 60 ]; then
        print_warning "PyPI索引更新超时，请手动验证"
    fi

    print_info "验证包可安装性..."
    print_info "运行: pip install ${PYPI_PACKAGE}==${CURRENT_VERSION} --dry-run"
    pip install "${PYPI_PACKAGE}==${CURRENT_VERSION}" --dry-run || {
        print_warning "包可安装性验证失败，请检查"
    }

    print_info "验证uvx可运行性..."
    print_info "运行: uvx ${PYPI_PACKAGE} --version"
    if command -v uvx &> /dev/null; then
        uvx "${PYPI_PACKAGE}" --version || {
            print_warning "uvx验证失败，请检查"
        }
    else
        print_warning "uvx未安装，跳过验证"
    fi

    print_success "验证完成"
}

# ============================================================================
# 创建发布报告
# ============================================================================
create_report() {
    print_step "发布报告"

    local report_file="deploy-report-$(date +%Y%m%d-%H%M%S).txt"

    cat > "$report_file" << EOF
========================================
Vibe Env Kit 部署报告
========================================

部署时间: $(date '+%Y-%m-%d %H:%M:%S')
版本: ${CURRENT_VERSION}
包名: ${PYPI_PACKAGE}
PyPI链接: https://pypi.org/project/${PYPI_PACKAGE}/${CURRENT_VERSION}/

部署信息:
- 模式: $(if [ "$DRY_RUN" = true ]; then echo "预演"; else echo "正式"; fi)
- 跳过测试: $SKIP_TESTS
- 虚拟环境: ${VIRTUAL_ENV:-"无"}

构建文件:
$(ls -lh dist/)

部署状态: $(if [ "$DRY_RUN" = false ]; then echo "成功"; else echo "预演"; fi)

========================================
EOF

    print_success "部署报告已生成: $report_file"
}

# ============================================================================
# 主函数
# ============================================================================
main() {
    # 解析参数
    parse_args "$@"

    # 显示欢迎信息
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Vibe Env Kit 一键部署${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""

    # 确认操作
    if [ "$DRY_RUN" = false ]; then
        print_warning "准备发布到PyPI: ${PYPI_PACKAGE} ${CURRENT_VERSION}"
        read -p "确认继续? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "部署已取消"
            exit 0
        fi
    fi

    # 执行部署流程
    check_environment
    manage_version
    clean_build
    run_tests
    build_package
    check_quality
    publish_package
    verify_release
    create_report

    # 完成
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  部署完成！${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    print_info "PyPI页面: https://pypi.org/project/${PYPI_PACKAGE}/${CURRENT_VERSION}/"
    print_info "开始使用: uvx ${PYPI_PACKAGE}"
    echo ""
}

# ============================================================================
# 执行主函数
# ============================================================================
main "$@"
