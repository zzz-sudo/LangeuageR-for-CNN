# ============================================================================
# 非交互式训练脚本 (run_training.R)
# 功能：直接执行CNN训练流程，无需交互
# ============================================================================

cat("=== 开始执行CNN训练流程 ===\n\n")

# 加载所有模块
cat("正在加载模块...\n")
source("data_manager.R")
source("cnn_model.R")
source("training.R")
source("visualization.R")
cat("所有模块加载完成！\n\n")

# 设置工作目录和随机种子
set.seed(42)

# 配置参数
CONFIG <- list(
  # 数据参数
  data_dir = "data",
  dataset_name = "mnist",
  
  # 模型参数
  input_shape = c(28, 28, 1),
  num_classes = 10,
  model_name = "mnist_cnn",
  
  # 训练参数
  epochs = 10,  # 减少到10轮用于测试
  batch_size = 32,
  validation_split = 0.2,
  learning_rate = 0.001,
  optimizer = "adam",
  patience = 5,  # 减少耐心值
  
  # 路径参数
  checkpoint_dir = "checkpoints",
  plots_dir = "plots",
  
  # 其他参数
  save_plots = TRUE,
  cleanup_old_checkpoints = TRUE
)

#' 创建项目摘要
create_project_summary <- function(history, evaluation_result, config) {
  cat("正在创建项目摘要...\n")
  
  # 获取最佳性能
  best_epoch <- which.max(history$metrics$val_accuracy)
  best_val_accuracy <- max(history$metrics$val_accuracy)
  
  summary_text <- paste(
    "=== R语言CNN项目摘要 ===\n",
    "项目名称: MNIST手写数字识别\n",
    "完成时间:", Sys.time(), "\n\n",
    
    "模型架构:\n",
    "  输入形状:", paste(config$input_shape, collapse = "x"), "\n",
    "  类别数量:", config$num_classes, "\n",
    "  优化器:", config$optimizer, "\n",
    "  学习率:", config$learning_rate, "\n\n",
    
    "训练结果:\n",
    "  总轮数:", length(history$metrics$loss), "\n",
    "  最佳轮数:", best_epoch, "\n",
    "  最佳验证准确率:", round(best_val_accuracy, 4), "\n",
    "  最终测试准确率:", round(evaluation_result$evaluation$accuracy, 4), "\n\n",
    
    "文件结构:\n",
    "  data_manager.R - 数据管理模块\n",
    "  cnn_model.R - CNN模型定义\n",
    "  training.R - 训练和checkpoints管理\n",
    "  visualization.R - 可视化模块\n",
    "  main.R - 主程序\n\n",
    
    "使用方法:\n",
    "  运行: source('main.R')\n",
    "  查看结果: 检查plots/和checkpoints/目录\n"
  )
  
  # 保存摘要
  summary_file <- "project_summary.txt"
  writeLines(summary_text, summary_file)
  cat("项目摘要已保存到:", summary_file, "\n")
  
  # 打印摘要
  cat("\n", summary_text, "\n")
}

# 主函数：执行完整的CNN训练流程
main <- function() {
  tryCatch({
    cat("开始执行CNN训练流程...\n\n")
    
    # 第一步：数据管理
    cat("第一步：数据管理\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    data_manager <- create_data_manager()
    data <- data_manager$load_data()
    data_manager$get_data_stats(data)
    
    # 第二步：构建模型
    cat("\n第二步：构建CNN模型\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    model <- build_and_compile_cnn(
      input_shape = CONFIG$input_shape,
      num_classes = CONFIG$num_classes,
      learning_rate = CONFIG$learning_rate,
      optimizer = CONFIG$optimizer
    )
    
    # 第三步：训练管理
    cat("\n第三步：模型训练\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    training_manager <- create_training_manager(
      checkpoint_dir = CONFIG$checkpoint_dir,
      model_name = CONFIG$model_name
    )
    
    # 开始训练
    history <- training_manager$train_model(
      model = model,
      data = data,
      epochs = CONFIG$epochs,
      batch_size = CONFIG$batch_size,
      validation_split = CONFIG$validation_split,
      learning_rate = CONFIG$learning_rate,
      patience = CONFIG$patience
    )
    
    # 第四步：模型评估
    cat("\n第四步：模型评估\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    evaluation_result <- training_manager$evaluate_model(model, data)
    
    # 第五步：可视化
    cat("\n第五步：结果可视化\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    visualization_manager <- create_visualization_manager(
      output_dir = CONFIG$plots_dir
    )
    
    # 创建所有可视化图表
    plots <- visualization_manager$create_all_plots(
      history = history,
      evaluation = evaluation_result$evaluation,
      confusion_matrix = evaluation_result$confusion_matrix,
      class_accuracy = evaluation_result$class_accuracy
    )
    
    # 第六步：checkpoints管理
    cat("\n第六步：Checkpoints管理\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    
    # 列出所有checkpoints
    cat("可用的checkpoints:\n")
    training_manager$list_checkpoints()
    
    # 清理旧的checkpoints
    if (CONFIG$cleanup_old_checkpoints) {
      cat("\n清理旧的checkpoints...\n")
      training_manager$cleanup_checkpoints(keep_latest = 3)
    }
    
    # 第七步：保存最终结果
    cat("\n第七步：保存最终结果\n")
    cat(paste(rep("=", 50), collapse = ""), "\n")
    
    # 保存训练配置
    config_file <- file.path(CONFIG$checkpoint_dir, "training_config.RData")
    save(CONFIG, history, evaluation_result, file = config_file)
    cat("训练配置和结果已保存到:", config_file, "\n")
    
    # 创建项目摘要
    create_project_summary(history, evaluation_result, CONFIG)
    
    cat("\n=== CNN训练流程完成！===\n")
    cat("结果文件保存在以下目录:\n")
    cat("  数据:", CONFIG$data_dir, "\n")
    cat("  模型:", CONFIG$checkpoint_dir, "\n")
    cat("  图表:", CONFIG$plots_dir, "\n")
    
  }, error = function(e) {
    cat("训练过程中发生错误:", e$message, "\n")
    cat("请检查错误信息并重试\n")
  })
}

# 直接执行主函数
cat("开始执行训练流程...\n")
main()
