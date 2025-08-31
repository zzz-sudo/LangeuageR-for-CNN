# ============================================================================
# R包安装脚本 (install_packages.R)
# 功能：自动安装CNN项目所需的所有R包
# ============================================================================

cat("=== R语言CNN项目依赖包安装 ===\n\n")

# 检查并安装必要的包
required_packages <- c(
  "keras",
  "tensorflow", 
  "dplyr",
  "readr",
  "caret",
  "ggplot2",
  "gridExtra",
  "reticulate",
  "purrr"
)

#' 安装单个包
#' @param package_name 包名
install_single_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE, quietly = TRUE)) {
    cat("正在安装", package_name, "...\n")
    tryCatch({
      install.packages(package_name, dependencies = TRUE)
      cat(package_name, "安装成功！\n")
      return(TRUE)
    }, error = function(e) {
      cat("安装", package_name, "失败:", e$message, "\n")
      return(FALSE)
    })
  } else {
    cat(package_name, "已安装\n")
    return(TRUE)
  }
}

#' 安装所有必需的包
install_all_packages <- function() {
  cat("开始安装必需的R包...\n\n")
  
  success_count <- 0
  total_count <- length(required_packages)
  
  for (package in required_packages) {
    if (install_single_package(package)) {
      success_count <- success_count + 1
    }
    cat("\n")
  }
  
  cat("安装完成！\n")
  cat("成功安装:", success_count, "/", total_count, "个包\n")
  
  if (success_count == total_count) {
    cat("所有包安装成功！现在可以运行CNN项目了。\n")
    
    # 尝试安装keras
    cat("\n正在设置keras环境...\n")
    tryCatch({
      library(keras)
      install_keras()
      cat("keras环境设置完成！\n")
    }, error = function(e) {
      cat("keras环境设置失败:", e$message, "\n")
      cat("请手动运行: library(keras); install_keras()\n")
    })
  } else {
    cat("部分包安装失败，请检查错误信息并手动安装。\n")
  }
}

#' 检查包是否可用
check_packages <- function() {
  cat("检查已安装的包...\n\n")
  
  available_packages <- character(0)
  missing_packages <- character(0)
  
  for (package in required_packages) {
    if (require(package, character.only = TRUE, quietly = TRUE)) {
      available_packages <- c(available_packages, package)
      cat("✓", package, "可用\n")
    } else {
      missing_packages <- c(missing_packages, package)
      cat("✗", package, "缺失\n")
    }
  }
  
  cat("\n总结:\n")
  cat("可用包:", length(available_packages), "/", length(required_packages), "\n")
  
  if (length(missing_packages) > 0) {
    cat("缺失包:", paste(missing_packages, collapse = ", "), "\n")
    cat("建议运行: install_all_packages()\n")
  } else {
    cat("所有必需的包都已安装！\n")
  }
  
  return(list(
    available = available_packages,
    missing = missing_packages
  ))
}

#' 显示帮助信息
show_install_help <- function() {
  cat("=== 安装脚本帮助 ===\n\n")
  cat("主要函数:\n")
  cat("  install_all_packages() - 安装所有必需的包\n")
  cat("  check_packages() - 检查包的安装状态\n")
  cat("  show_install_help() - 显示此帮助信息\n\n")
  
  cat("安装说明:\n")
  cat("  1. 首次使用请运行: install_all_packages()\n")
  cat("  2. 检查安装状态: check_packages()\n")
  cat("  3. 安装完成后运行: source('main.R')\n\n")
  
  cat("注意事项:\n")
  cat("  - 确保网络连接正常\n")
  cat("  - 某些包可能需要较长时间下载\n")
  cat("  - 如果安装失败，请检查R版本和网络设置\n")
}

# 主程序
cat("欢迎使用R语言CNN项目安装脚本！\n")
cat("输入 show_install_help() 查看使用说明\n")
cat("输入 check_packages() 检查包状态\n")
cat("输入 install_all_packages() 开始安装\n\n")

# 自动检查当前状态
cat("正在检查当前包状态...\n")
current_status <- check_packages()

if (length(current_status$missing) == 0) {
  cat("\n所有包都已安装！可以直接运行CNN项目。\n")
  cat("运行: source('main.R')\n")
} else {
  cat("\n检测到缺失的包，建议运行安装程序。\n")
  cat("运行: install_all_packages()\n")
}
