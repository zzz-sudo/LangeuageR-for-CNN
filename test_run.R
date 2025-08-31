# ============================================================================
# 测试运行脚本 (test_run.R)
# 功能：测试所有模块是否正常工作
# ============================================================================

cat("=== 开始测试R语言CNN项目 ===\n\n")

# 检查R版本
cat("R版本:", R.version.string, "\n")
cat("当前工作目录:", getwd(), "\n\n")

# 检查必要的包
required_packages <- c("keras", "tensorflow", "dplyr", "readr", "caret", "ggplot2", "gridExtra", "reticulate", "purrr")

cat("检查必要的R包...\n")
for (pkg in required_packages) {
  if (require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat("✓", pkg, "已加载\n")
  } else {
    cat("✗", pkg, "未安装或无法加载\n")
  }
}
cat("\n")

# 尝试加载模块
cat("尝试加载项目模块...\n")

tryCatch({
  # 加载数据管理模块
  cat("加载 data_manager.R...\n")
  source("data_manager.R")
  cat("✓ data_manager.R 加载成功\n")
  
  # 加载CNN模型模块
  cat("加载 cnn_model.R...\n")
  source("cnn_model.R")
  cat("✓ cnn_model.R 加载成功\n")
  
  # 加载训练模块
  cat("加载 training.R...\n")
  source("training.R")
  cat("✓ training.R 加载成功\n")
  
  # 加载可视化模块
  cat("加载 visualization.R...\n")
  source("visualization.R")
  cat("✓ visualization.R 加载成功\n")
  
  cat("\n所有模块加载成功！\n\n")
  
  # 测试创建管理器
  cat("测试创建管理器...\n")
  
  # 测试数据管理器
  cat("创建数据管理器...\n")
  dm <- create_data_manager()
  cat("✓ 数据管理器创建成功\n")
  
  # 测试CNN构建器
  cat("创建CNN构建器...\n")
  builder <- create_cnn_builder()
  cat("✓ CNN构建器创建成功\n")
  
  # 测试训练管理器
  cat("创建训练管理器...\n")
  tm <- create_training_manager()
  cat("✓ 训练管理器创建成功\n")
  
  # 测试可视化管理器
  cat("创建可视化管理器...\n")
  vm <- create_visualization_manager()
  cat("✓ 可视化管理器创建成功\n")
  
  cat("\n=== 所有测试通过！===\n")
  cat("现在可以运行 main() 开始完整训练流程\n")
  
}, error = function(e) {
  cat("测试过程中发生错误:", e$message, "\n")
  cat("错误类型:", class(e)[1], "\n")
  cat("请检查错误信息并修复\n")
})

# 显示可用的函数
cat("\n可用的主要函数:\n")
cat("  main() - 执行完整的CNN训练流程\n")
cat("  quick_test() - 快速测试所有模块\n")
cat("  show_help() - 显示帮助信息\n")
