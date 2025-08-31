# ============================================================================
# 可视化模块 (visualization.R)
# 功能：训练过程可视化、模型性能分析和结果展示
# ============================================================================

library(ggplot2)
library(gridExtra)
library(dplyr)

#' 可视化管理器类
VisualizationManager <- R6::R6Class("VisualizationManager",
  public = list(
    
    #' 初始化可视化管理器
    #' @param output_dir 输出目录
    initialize = function(output_dir = "plots") {
      private$output_dir <- output_dir
      private$create_directories()
    },
    
    #' 绘制训练历史曲线
    #' @param history 训练历史
    #' @param save_plot 是否保存图片
    #' @param filename 保存文件名
    #' @return 训练历史图
    plot_training_history = function(history, save_plot = TRUE, filename = "training_history.png") {
      cat("正在绘制训练历史曲线...\n")
      
      # 提取训练历史数据
      metrics <- history$metrics
      
      # 创建损失曲线
      loss_plot <- ggplot() +
        geom_line(aes(x = 1:length(metrics$loss), y = metrics$loss, color = "训练损失")) +
        geom_line(aes(x = 1:length(metrics$val_loss), y = metrics$val_loss, color = "验证损失")) +
        labs(title = "训练和验证损失", x = "轮数", y = "损失", color = "类型") +
        theme_minimal() +
        theme(legend.position = "bottom") +
        scale_color_manual(values = c("训练损失" = "blue", "验证损失" = "red"))
      
      # 创建准确率曲线
      accuracy_plot <- ggplot() +
        geom_line(aes(x = 1:length(metrics$accuracy), y = metrics$accuracy, color = "训练准确率")) +
        geom_line(aes(x = 1:length(metrics$val_accuracy), y = metrics$val_accuracy, color = "验证准确率")) +
        labs(title = "训练和验证准确率", x = "轮数", y = "准确率", color = "类型") +
        theme_minimal() +
        theme(legend.position = "bottom") +
        scale_color_manual(values = c("训练准确率" = "green", "验证准确率" = "orange")) +
        ylim(0, 1)
      
      # 组合图表
      combined_plot <- grid.arrange(loss_plot, accuracy_plot, ncol = 2)
      
      # 保存图片
      if (save_plot) {
        plot_path <- file.path(private$output_dir, filename)
        ggsave(plot_path, combined_plot, width = 12, height = 6, dpi = 300)
        cat("训练历史图已保存到:", plot_path, "\n")
      }
      
      return(combined_plot)
    },
    
    #' 绘制混淆矩阵热力图
    #' @param confusion_matrix 混淆矩阵
    #' @param save_plot 是否保存图片
    #' @param filename 保存文件名
    #' @return 混淆矩阵热力图
    plot_confusion_matrix = function(confusion_matrix, save_plot = TRUE, filename = "confusion_matrix.png") {
      cat("正在绘制混淆矩阵热力图...\n")
      
      # 转换为数据框
      cm_df <- as.data.frame(confusion_matrix)
      names(cm_df) <- c("Predicted", "Actual", "Count")
      
      # 创建热力图
      heatmap_plot <- ggplot(cm_df, aes(x = Actual, y = Predicted, fill = Count)) +
        geom_tile() +
        geom_text(aes(label = Count), color = "white", size = 3) +
        scale_fill_gradient(low = "lightblue", high = "darkblue") +
        labs(title = "混淆矩阵热力图", x = "实际类别", y = "预测类别") +
        theme_minimal() +
        theme(axis.text.x = element_text(angle = 45, hjust = 1))
      
      # 保存图片
      if (save_plot) {
        plot_path <- file.path(private$output_dir, filename)
        ggsave(plot_path, heatmap_plot, width = 8, height = 6, dpi = 300)
        cat("混淆矩阵图已保存到:", plot_path, "\n")
      }
      
      return(heatmap_plot)
    },
    
    #' 绘制类别准确率柱状图
    #' @param class_accuracy 各类别准确率
    #' @param save_plot 是否保存图片
    #' @param filename 保存文件名
    #' @return 类别准确率图
    plot_class_accuracy = function(class_accuracy, save_plot = TRUE, filename = "class_accuracy.png") {
      cat("正在绘制类别准确率柱状图...\n")
      
      # 转换为数据框
      class_df <- data.frame(
        Class = names(class_accuracy),
        Accuracy = as.numeric(class_accuracy)
      )
      
      # 创建柱状图
      accuracy_plot <- ggplot(class_df, aes(x = Class, y = Accuracy, fill = Accuracy)) +
        geom_bar(stat = "identity") +
        geom_text(aes(label = sprintf("%.3f", Accuracy)), vjust = -0.5, size = 3) +
        scale_fill_gradient(low = "red", high = "green") +
        labs(title = "各类别准确率", x = "类别", y = "准确率") +
        theme_minimal() +
        theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
        ylim(0, 1)
      
      # 保存图片
      if (save_plot) {
        plot_path <- file.path(private$output_dir, filename)
        ggsave(plot_path, accuracy_plot, width = 10, height = 6, dpi = 300)
        cat("类别准确率图已保存到:", plot_path, "\n")
      }
      
      return(accuracy_plot)
    },
    
    #' 绘制学习率变化曲线
    #' @param history 训练历史
    #' @param save_plot 是否保存图片
    #' @param filename 保存文件名
    #' @return 学习率变化图
    plot_learning_rate = function(history, save_plot = TRUE, filename = "learning_rate.png") {
      cat("正在绘制学习率变化曲线...\n")
      
      # 检查是否有学习率信息
      if (!is.null(history$metrics$lr)) {
        lr_data <- data.frame(
          Epoch = 1:length(history$metrics$lr),
          LearningRate = history$metrics$lr
        )
        
        lr_plot <- ggplot(lr_data, aes(x = Epoch, y = LearningRate)) +
          geom_line(color = "purple", size = 1) +
          geom_point(color = "purple", size = 2) +
          labs(title = "学习率变化", x = "轮数", y = "学习率") +
          theme_minimal() +
          scale_y_log10()
        
        # 保存图片
        if (save_plot) {
          plot_path <- file.path(private$output_dir, filename)
          ggsave(plot_path, lr_plot, width = 10, height = 6, dpi = 300)
          cat("学习率变化图已保存到:", plot_path, "\n")
        }
        
        return(lr_plot)
      } else {
        cat("训练历史中没有学习率信息\n")
        return(NULL)
      }
    },
    
    #' 创建训练摘要报告
    #' @param history 训练历史
    #' @param evaluation 评估结果
    #' @param save_report 是否保存报告
    #' @param filename 保存文件名
    #' @return 训练摘要
    create_training_summary = function(history, evaluation, save_report = TRUE, filename = "training_summary.txt") {
      cat("正在创建训练摘要报告...\n")
      
      # 获取最佳性能
      best_epoch <- which.max(history$metrics$val_accuracy)
      best_val_accuracy <- max(history$metrics$val_accuracy)
      best_val_loss <- min(history$metrics$val_loss)
      
      # 创建摘要文本
      summary_text <- paste(
        "=== CNN训练摘要报告 ===\n",
        "训练时间:", Sys.time(), "\n\n",
        
        "训练参数:\n",
        "  总轮数:", length(history$metrics$loss), "\n",
        "  最佳轮数:", best_epoch, "\n\n",
        
        "最佳性能:\n",
        "  验证准确率:", round(best_val_accuracy, 4), "\n",
        "  验证损失:", round(best_val_loss, 4), "\n\n",
        
        "最终性能:\n",
        "  测试集准确率:", round(evaluation$accuracy, 4), "\n",
        "  测试集损失:", round(evaluation$loss, 4), "\n\n",
        
        "训练趋势:\n",
        "  训练损失变化:", round(history$metrics$loss[1] - tail(history$metrics$loss, 1), 4), "\n",
        "  验证损失变化:", round(history$metrics$val_loss[1] - tail(history$metrics$val_loss, 1), 4), "\n",
        "  训练准确率变化:", round(tail(history$metrics$accuracy, 1) - history$metrics$accuracy[1], 4), "\n",
        "  验证准确率变化:", round(tail(history$metrics$val_accuracy, 1) - history$metrics$val_accuracy[1], 4), "\n"
      )
      
      # 打印摘要
      cat(summary_text)
      
      # 保存报告
      if (save_report) {
        report_path <- file.path(private$output_dir, filename)
        writeLines(summary_text, report_path)
        cat("训练摘要报告已保存到:", report_path, "\n")
      }
      
      return(summary_text)
    },
    
    #' 创建所有可视化图表
    #' @param history 训练历史
    #' @param evaluation 评估结果
    #' @param confusion_matrix 混淆矩阵
    #' @param class_accuracy 类别准确率
    #' @return 所有图表列表
    create_all_plots = function(history, evaluation, confusion_matrix, class_accuracy) {
      cat("正在创建所有可视化图表...\n")
      
      plots <- list()
      
      # 训练历史
      plots$training_history <- self$plot_training_history(history)
      
      # 混淆矩阵
      plots$confusion_matrix <- self$plot_confusion_matrix(confusion_matrix)
      
      # 类别准确率
      plots$class_accuracy <- self$plot_class_accuracy(class_accuracy)
      
      # 学习率变化
      plots$learning_rate <- self$plot_learning_rate(history)
      
      # 训练摘要
      plots$summary <- self$create_training_summary(history, evaluation)
      
      cat("所有可视化图表创建完成！\n")
      return(plots)
    }
  ),
  
  private = list(
    output_dir = NULL,
    
    #' 创建必要的目录
    create_directories = function() {
      if (!dir.exists(private$output_dir)) {
        dir.create(private$output_dir, recursive = TRUE)
        cat("创建可视化输出目录:", private$output_dir, "\n")
      }
    }
  )
)

#' 创建可视化管理器
#' @param output_dir 输出目录
#' @return VisualizationManager实例
create_visualization_manager <- function(output_dir = "plots") {
  VisualizationManager$new(output_dir)
}

# 测试函数
if (FALSE) {
  # 创建可视化管理器
  vm <- create_visualization_manager()
  
  # 模拟训练历史数据
  mock_history <- list(
    metrics = list(
      loss = runif(10, 0.1, 0.5),
      val_loss = runif(10, 0.15, 0.6),
      accuracy = runif(10, 0.7, 0.95),
      val_accuracy = runif(10, 0.65, 0.9)
    )
  )
  
  # 绘制训练历史
  vm$plot_training_history(mock_history)
}
