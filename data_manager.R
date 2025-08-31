# ============================================================================
# 数据管理模块 (data_manager.R)
# 功能：数据集下载、加载、预处理和标准化
# ============================================================================

library(readr)
library(dplyr)
library(keras)

#' 数据管理类
DataManager <- R6::R6Class("DataManager",
  public = list(
    
    #' 初始化数据管理器
    #' @param data_dir 数据存储目录
    #' @param dataset_name 数据集名称
    initialize = function(data_dir = "data", dataset_name = "mnist") {
      private$data_dir <- data_dir
      private$dataset_name <- dataset_name
      private$create_directories()
    },
    
    #' 下载MNIST数据集
    #' @return 下载状态
    download_mnist = function() {
      cat("正在下载MNIST数据集...\n")
      
      tryCatch({
        # 使用keras内置的MNIST数据集
        mnist <- dataset_mnist()
        
        # 保存为CSV格式
        private$save_mnist_to_csv(mnist)
        
        cat("MNIST数据集下载完成！\n")
        return(TRUE)
      }, error = function(e) {
        cat("下载失败:", e$message, "\n")
        return(FALSE)
      })
    },
    
    #' 从本地加载数据
    #' @return 训练和测试数据列表
    load_data = function() {
      cat("正在从本地加载数据...\n")
      
      # 检查数据文件是否存在
      train_file <- file.path(private$data_dir, "mnist_train.csv")
      test_file <- file.path(private$data_dir, "mnist_test.csv")
      
      if (!file.exists(train_file) || !file.exists(test_file)) {
        cat("本地数据文件不存在，正在下载...\n")
        self$download_mnist()
      }
      
      # 加载训练数据
      train_data <- read_csv(train_file, col_types = cols())
      test_data <- read_csv(test_file, col_types = cols())
      
      # 分离特征和标签
      x_train <- as.matrix(train_data[, -1]) / 255.0
      y_train <- as.matrix(train_data[, 1])
      x_test <- as.matrix(test_data[, -1]) / 255.0
      y_test <- as.matrix(test_data[, 1])
      
      # 重塑为CNN输入格式 (样本数, 高度, 宽度, 通道数)
      x_train <- array_reshape(x_train, c(nrow(x_train), 28, 28, 1))
      x_test <- array_reshape(x_test, c(nrow(x_test), 28, 28, 1))
      
      # 转换为分类标签
      y_train <- to_categorical(y_train, 10)
      y_test <- to_categorical(y_test, 10)
      
      cat("数据加载完成！\n")
      cat("训练集形状:", dim(x_train), "\n")
      cat("测试集形状:", dim(x_test), "\n")
      
      return(list(
        x_train = x_train,
        y_train = y_train,
        x_test = x_test,
        y_test = y_test
      ))
    },
    
    #' 获取数据统计信息
    #' @param data 数据列表
    #' @return 数据统计信息
    get_data_stats = function(data) {
      cat("\n=== 数据统计信息 ===\n")
      cat("训练集样本数:", nrow(data$x_train), "\n")
      cat("测试集样本数:", nrow(data$x_test), "\n")
      cat("图像尺寸:", dim(data$x_train)[2:3], "\n")
      cat("类别数:", ncol(data$y_train), "\n")
      
      # 类别分布
      train_labels <- apply(data$y_train, 1, which.max) - 1
      test_labels <- apply(data$y_test, 1, which.max) - 1
      
      cat("\n训练集类别分布:\n")
      print(table(train_labels))
      
      cat("\n测试集类别分布:\n")
      print(table(test_labels))
    }
  ),
  
  private = list(
    data_dir = NULL,
    dataset_name = NULL,
    
    #' 创建必要的目录
    create_directories = function() {
      if (!dir.exists(private$data_dir)) {
        dir.create(private$data_dir, recursive = TRUE)
        cat("创建数据目录:", private$data_dir, "\n")
      }
    },
    
    #' 将MNIST数据保存为CSV格式
    #' @param mnist_data MNIST数据集
    save_mnist_to_csv = function(mnist_data) {
      # 训练数据
      train_images <- mnist_data$train$x
      train_labels <- mnist_data$train$y
      
      # 测试数据
      test_images <- mnist_data$test$x
      test_labels <- mnist_data$test$y
      
      # 重塑为2D矩阵
      train_flat <- array_reshape(train_images, c(dim(train_images)[1], -1))
      test_flat <- array_reshape(test_images, c(dim(test_images)[1], -1))
      
      # 添加标签列
      train_df <- data.frame(label = train_labels, train_flat)
      test_df <- data.frame(label = test_labels, test_flat)
      
      # 保存为CSV
      train_file <- file.path(private$data_dir, "mnist_train.csv")
      test_file <- file.path(private$data_dir, "mnist_test.csv")
      
      write_csv(train_df, train_file)
      write_csv(test_df, test_file)
      
      cat("数据已保存到:", private$data_dir, "\n")
    }
  )
)

#' 创建数据管理器实例
#' @return DataManager实例
create_data_manager <- function() {
  DataManager$new()
}

# 测试函数
if (FALSE) {
  # 创建数据管理器
  dm <- create_data_manager()
  
  # 加载数据
  data <- dm$load_data()
  
  # 显示统计信息
  dm$get_data_stats(data)
}
