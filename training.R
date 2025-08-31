# ============================================================================
# 训练模块 (training.R)
# 功能：模型训练、checkpoints管理、早停机制和训练监控
# ============================================================================

library(keras)
library(dplyr)

#' 训练管理器类
TrainingManager <- R6::R6Class("TrainingManager",
  public = list(
    
    #' 初始化训练管理器
    #' @param checkpoint_dir checkpoints保存目录
    #' @param model_name 模型名称
    initialize = function(checkpoint_dir = "checkpoints", model_name = "mnist_cnn") {
      private$checkpoint_dir <- checkpoint_dir
      private$model_name <- model_name
      private$create_directories()
      private$training_history <- list()
    },
    
    #' 训练模型
    #' @param model 要训练的模型
    #' @param data 训练数据
    #' @param epochs 训练轮数
    #' @param batch_size 批次大小
    #' @param validation_split 验证集比例
    #' @param learning_rate 学习率
    #' @param patience 早停耐心值
    #' @return 训练历史
    train_model = function(model, data, epochs = 50, batch_size = 32, 
                          validation_split = 0.2, learning_rate = 0.001, patience = 10) {
      
      cat("开始训练模型...\n")
      cat("训练参数:\n")
      cat("  轮数:", epochs, "\n")
      cat("  批次大小:", batch_size, "\n")
      cat("  验证集比例:", validation_split, "\n")
      cat("  学习率:", learning_rate, "\n")
      cat("  早停耐心值:", patience, "\n\n")
      
      # 设置回调函数
      callbacks <- private$setup_callbacks(learning_rate, patience)
      
      # 开始训练
      start_time <- Sys.time()
      
      history <- model %>% fit(
        x = data$x_train,
        y = data$y_train,
        epochs = epochs,
        batch_size = batch_size,
        validation_split = validation_split,
        callbacks = callbacks,
        verbose = 1
      )
      
      end_time <- Sys.time()
      training_time <- difftime(end_time, start_time, units = "mins")
      
      cat("\n训练完成！\n")
      cat("总训练时间:", round(training_time, 2), "分钟\n")
      
      # 保存训练历史
      private$training_history <- history
      
      # 保存最终模型
      self$save_final_model(model)
      
      return(history)
    },
    
    #' 保存最终模型
    #' @param model 训练好的模型
    save_final_model = function(model) {
      final_model_path <- file.path(private$checkpoint_dir, paste0(private$model_name, "_final"))
      save_model_tf(model, final_model_path)
      cat("最终模型已保存到:", final_model_path, "\n")
    },
    
    #' 加载最佳模型
    #' @return 最佳模型
    load_best_model = function() {
      best_model_path <- file.path(private$checkpoint_dir, paste0(private$model_name, "_best"))
      
      if (!dir.exists(best_model_path)) {
        stop("最佳模型不存在，请先训练模型")
      }
      
      model <- load_model_tf(best_model_path)
      cat("最佳模型已加载:", best_model_path, "\n")
      return(model)
    },
    
    #' 加载最终模型
    #' @return 最终模型
    load_final_model = function() {
      final_model_path <- file.path(private$checkpoint_dir, paste0(private$model_name, "_final"))
      
      if (!dir.exists(final_model_path)) {
        stop("最终模型不存在，请先训练模型")
      }
      
      model <- load_model_tf(final_model_path)
      cat("最终模型已加载:", final_model_path, "\n")
      return(model)
    },
    
    #' 获取训练历史
    #' @return 训练历史数据
    get_training_history = function() {
      return(private$training_history)
    },
    
    #' 获取checkpoints列表
    #' @return checkpoints文件列表
    list_checkpoints = function() {
      if (!dir.exists(private$checkpoint_dir)) {
        return(character(0))
      }
      
      checkpoints <- list.dirs(private$checkpoint_dir, full.names = FALSE, recursive = FALSE)
      checkpoints <- checkpoints[checkpoints != ""]
      
      if (length(checkpoints) == 0) {
        cat("没有找到checkpoints\n")
        return(character(0))
      }
      
      cat("可用的checkpoints:\n")
      for (cp in checkpoints) {
        cat("  -", cp, "\n")
      }
      
      return(checkpoints)
    },
    
    #' 清理旧的checkpoints
    #' @param keep_latest 保留最新的几个checkpoints
    cleanup_checkpoints = function(keep_latest = 3) {
      checkpoints <- self$list_checkpoints()
      
      if (length(checkpoints) <= keep_latest) {
        cat("checkpoints数量不足，无需清理\n")
        return()
      }
      
      # 按修改时间排序
      checkpoint_paths <- file.path(private$checkpoint_dir, checkpoints)
      file_info <- file.info(checkpoint_paths)
      file_info$path <- checkpoint_paths
      file_info <- file_info[order(file_info$mtime, decreasing = TRUE), ]
      
      # 删除旧的checkpoints
      to_delete <- file_info$path[(keep_latest + 1):nrow(file_info)]
      
      for (path in to_delete) {
        unlink(path, recursive = TRUE)
        cat("已删除:", basename(path), "\n")
      }
      
      cat("清理完成，保留了", keep_latest, "个最新的checkpoints\n")
    },
    
    #' 评估模型性能
    #' @param model 要评估的模型
    #' @param data 测试数据
    #' @return 评估结果
    evaluate_model = function(model, data) {
      cat("正在评估模型性能...\n")
      
      # 在测试集上评估
      evaluation <- model %>% evaluate(data$x_test, data$y_test, verbose = 0)
      
      cat("\n=== 模型评估结果 ===\n")
      cat("测试集损失:", round(evaluation$loss, 4), "\n")
      cat("测试集准确率:", round(evaluation$accuracy, 4), "\n")
      
      # 预测并计算详细指标
      predictions <- model %>% predict(data$x_test, verbose = 0)
      predicted_classes <- apply(predictions, 1, which.max) - 1
      true_classes <- apply(data$y_test, 1, which.max) - 1
      
      # 计算混淆矩阵
      confusion_matrix <- table(Predicted = predicted_classes, Actual = true_classes)
      
      cat("\n混淆矩阵:\n")
      print(confusion_matrix)
      
      # 计算每个类别的准确率
      class_accuracy <- diag(confusion_matrix) / colSums(confusion_matrix)
      cat("\n各类别准确率:\n")
      for (i in 1:length(class_accuracy)) {
        cat("  类别", i-1, ":", round(class_accuracy[i], 4), "\n")
      }
      
      return(list(
        evaluation = evaluation,
        confusion_matrix = confusion_matrix,
        class_accuracy = class_accuracy
      ))
    }
  ),
  
  private = list(
    checkpoint_dir = NULL,
    model_name = NULL,
    training_history = NULL,
    
    #' 创建必要的目录
    create_directories = function() {
      if (!dir.exists(private$checkpoint_dir)) {
        dir.create(private$checkpoint_dir, recursive = TRUE)
        cat("创建checkpoints目录:", private$checkpoint_dir, "\n")
      }
    },
    
    #' 设置训练回调函数
    #' @param learning_rate 学习率
    #' @param patience 早停耐心值
    #' @return 回调函数列表
    setup_callbacks = function(learning_rate, patience) {
      # 模型检查点保存
      checkpoint_path <- file.path(private$checkpoint_dir, paste0(private$model_name, "_best"))
      checkpoint_callback <- callback_model_checkpoint(
        filepath = checkpoint_path,
        monitor = "val_accuracy",
        save_best_only = TRUE,
        save_weights_only = FALSE,
        mode = "max",
        verbose = 1
      )
      
      # 早停机制
      early_stopping_callback <- callback_early_stopping(
        monitor = "val_loss",
        patience = patience,
        restore_best_weights = TRUE,
        verbose = 1
      )
      
      # 学习率衰减
      reduce_lr_callback <- callback_reduce_lr_on_plateau(
        monitor = "val_loss",
        factor = 0.5,
        patience = patience %/% 2,
        min_lr = learning_rate * 0.0001,
        verbose = 1
      )
      
      # 训练进度条
      progress_callback <- callback_progbar_logger(count_mode = "steps")
      
      return(list(
        checkpoint_callback,
        early_stopping_callback,
        reduce_lr_callback,
        progress_callback
      ))
    }
  )
)

#' 创建训练管理器
#' @param checkpoint_dir checkpoints保存目录
#' @param model_name 模型名称
#' @return TrainingManager实例
create_training_manager <- function(checkpoint_dir = "checkpoints", model_name = "mnist_cnn") {
  TrainingManager$new(checkpoint_dir, model_name)
}

# 测试函数
if (FALSE) {
  # 创建训练管理器
  tm <- create_training_manager()
  
  # 列出checkpoints
  tm$list_checkpoints()
  
  # 清理旧checkpoints
  tm$cleanup_checkpoints(keep_latest = 2)
}
