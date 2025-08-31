# ============================================================================
# CNN模型模块 (cnn_model.R)
# 功能：定义CNN架构、编译模型和模型管理
# ============================================================================

library(keras)

#' CNN模型构建器类
CNNModelBuilder <- R6::R6Class("CNNModelBuilder",
  public = list(
    
    #' 初始化模型构建器
    #' @param input_shape 输入形状
    #' @param num_classes 类别数量
    #' @param model_name 模型名称
    initialize = function(input_shape = c(28, 28, 1), num_classes = 10, model_name = "mnist_cnn") {
      private$input_shape <- input_shape
      private$num_classes <- num_classes
      private$model_name <- model_name
      private$model <- NULL
    },
    
    #' 构建CNN模型
    #' @return 编译好的模型
    build_model = function() {
      cat("正在构建CNN模型...\n")
      
      # 定义模型架构
      private$model <- keras_model_sequential(name = private$model_name) %>%
        
        # 第一个卷积块
        layer_conv_2d(filters = 32, kernel_size = c(3, 3), activation = "relu", 
                      input_shape = private$input_shape, name = "conv1") %>%
        layer_conv_2d(filters = 32, kernel_size = c(3, 3), activation = "relu", name = "conv2") %>%
        layer_max_pooling_2d(pool_size = c(2, 2), name = "pool1") %>%
        layer_dropout(rate = 0.25, name = "dropout1") %>%
        
        # 第二个卷积块
        layer_conv_2d(filters = 64, kernel_size = c(3, 3), activation = "relu", name = "conv3") %>%
        layer_conv_2d(filters = 64, kernel_size = c(3, 3), activation = "relu", name = "conv4") %>%
        layer_max_pooling_2d(pool_size = c(2, 2), name = "pool2") %>%
        layer_dropout(rate = 0.25, name = "dropout2") %>%
        
        # 全连接层
        layer_flatten(name = "flatten") %>%
        layer_dense(units = 512, activation = "relu", name = "dense1") %>%
        layer_dropout(rate = 0.5, name = "dropout3") %>%
        layer_dense(units = private$num_classes, activation = "softmax", name = "output")
      
      cat("模型架构构建完成！\n")
      return(private$model)
    },
    
    #' 编译模型
    #' @param learning_rate 学习率
    #' @param optimizer 优化器类型
    #' @return 编译后的模型
    compile_model = function(learning_rate = 0.001, optimizer = "adam") {
      if (is.null(private$model)) {
        stop("请先构建模型！")
      }
      
      cat("正在编译模型...\n")
      
      # 选择优化器
      if (optimizer == "adam") {
        opt <- optimizer_adam(learning_rate = learning_rate)
      } else if (optimizer == "sgd") {
        opt <- optimizer_sgd(learning_rate = learning_rate, momentum = 0.9)
      } else if (optimizer == "rmsprop") {
        opt <- optimizer_rmsprop(learning_rate = learning_rate)
      } else {
        opt <- optimizer_adam(learning_rate = learning_rate)
      }
      
      # 编译模型
      private$model %>% compile(
        loss = "categorical_crossentropy",
        optimizer = opt,
        metrics = c("accuracy")
      )
      
      cat("模型编译完成！\n")
      return(private$model)
    },
    
    #' 获取模型摘要
    #' @return 模型摘要信息
    get_model_summary = function() {
      if (is.null(private$model)) {
        stop("模型尚未构建！")
      }
      
      cat("\n=== CNN模型摘要 ===\n")
      print(summary(private$model))
      
      # 计算参数数量
      total_params <- count_params(private$model)
      trainable_params <- count_params(private$model, trainable = TRUE)
      
      cat("\n参数统计:\n")
      cat("总参数数:", total_params, "\n")
      cat("可训练参数数:", trainable_params, "\n")
    },
    
    #' 获取模型
    #' @return 模型对象
    get_model = function() {
      return(private$model)
    },
    
    #' 保存模型
    #' @param filepath 保存路径
    save_model = function(filepath) {
      if (is.null(private$model)) {
        stop("模型尚未构建！")
      }
      
      save_model_tf(private$model, filepath)
      cat("模型已保存到:", filepath, "\n")
    },
    
    #' 加载模型
    #' @param filepath 模型路径
    load_model = function(filepath) {
      if (!file.exists(filepath)) {
        stop("模型文件不存在:", filepath)
      }
      
      private$model <- load_model_tf(filepath)
      cat("模型已从", filepath, "加载\n")
      return(private$model)
    }
  ),
  
  private = list(
    input_shape = NULL,
    num_classes = NULL,
    model_name = NULL,
    model = NULL
  )
)

#' 创建CNN模型构建器
#' @param input_shape 输入形状
#' @param num_classes 类别数量
#' @param model_name 模型名称
#' @return CNNModelBuilder实例
create_cnn_builder <- function(input_shape = c(28, 28, 1), num_classes = 10, model_name = "mnist_cnn") {
  CNNModelBuilder$new(input_shape, num_classes, model_name)
}

#' 构建并编译完整的CNN模型
#' @param input_shape 输入形状
#' @param num_classes 类别数量
#' @param learning_rate 学习率
#' @param optimizer 优化器类型
#' @return 编译好的模型
build_and_compile_cnn <- function(input_shape = c(28, 28, 1), 
                                 num_classes = 10, 
                                 learning_rate = 0.001, 
                                 optimizer = "adam") {
  
  # 创建模型构建器
  builder <- create_cnn_builder(input_shape, num_classes)
  
  # 构建模型
  model <- builder$build_model()
  
  # 编译模型
  compiled_model <- builder$compile_model(learning_rate, optimizer)
  
  # 显示模型摘要
  builder$get_model_summary()
  
  return(compiled_model)
}

# 测试函数
if (FALSE) {
  # 创建并构建模型
  model <- build_and_compile_cnn()
  
  # 保存模型
  builder <- create_cnn_builder()
  builder$save_model("test_model")
}
