# ============================================================================
# 项目配置文件 (config.R)
# 功能：集中管理CNN项目的所有配置参数
# ============================================================================

#' 项目配置类
ProjectConfig <- R6::R6Class("ProjectConfig",
  public = list(
    
    #' 初始化配置
    initialize = function() {
      private$load_default_config()
    },
    
    #' 获取配置值
    #' @param key 配置键名
    #' @return 配置值
    get = function(key) {
      if (key %in% names(private$config)) {
        return(private$config[[key]])
      } else {
        stop("配置键 '", key, "' 不存在")
      }
    },
    
    #' 设置配置值
    #' @param key 配置键名
    #' @param value 配置值
    set = function(key, value) {
      if (key %in% names(private$config)) {
        private$config[[key]] <- value
        cat("配置已更新:", key, "=", value, "\n")
      } else {
        stop("配置键 '", key, "' 不存在")
      }
    },
    
    #' 获取所有配置
    #' @return 配置列表
    get_all = function() {
      return(private$config)
    },
    
    #' 显示当前配置
    show_config = function() {
      cat("=== 当前项目配置 ===\n")
      for (key in names(private$config)) {
        cat(sprintf("%-20s: %s\n", key, toString(private$config[[key]])))
      }
      cat("\n")
    },
    
    #' 保存配置到文件
    #' @param filepath 文件路径
    save_config = function(filepath = "project_config.RData") {
      save(private$config, file = filepath)
      cat("配置已保存到:", filepath, "\n")
    },
    
    #' 从文件加载配置
    #' @param filepath 文件路径
    load_config = function(filepath = "project_config.RData") {
      if (file.exists(filepath)) {
        load(filepath, envir = private)
        cat("配置已从", filepath, "加载\n")
      } else {
        cat("配置文件不存在，使用默认配置\n")
      }
    },
    
    #' 重置为默认配置
    reset_to_default = function() {
      private$load_default_config()
      cat("配置已重置为默认值\n")
    }
  ),
  
  private = list(
    config = list(),
    
    #' 加载默认配置
    load_default_config = function() {
      private$config <- list(
        # 数据配置
        data = list(
          data_dir = "data",
          dataset_name = "mnist",
          download_if_missing = TRUE,
          validation_split = 0.2
        ),
        
        # 模型配置
        model = list(
          input_shape = c(28, 28, 1),
          num_classes = 10,
          model_name = "mnist_cnn",
          architecture = "cnn"
        ),
        
        # 训练配置
        training = list(
          epochs = 30,
          batch_size = 32,
          learning_rate = 0.001,
          optimizer = "adam",
          patience = 10,
          early_stopping = TRUE,
          reduce_lr_on_plateau = TRUE
        ),
        
        # 路径配置
        paths = list(
          checkpoint_dir = "checkpoints",
          plots_dir = "plots",
          logs_dir = "logs",
          models_dir = "models"
        ),
        
        # 可视化配置
        visualization = list(
          save_plots = TRUE,
          plot_format = "png",
          plot_dpi = 300,
          plot_width = 10,
          plot_height = 6
        ),
        
        # 系统配置
        system = list(
          random_seed = 42,
          gpu_memory_growth = TRUE,
          mixed_precision = FALSE,
          num_workers = 4
        ),
        
        # 日志配置
        logging = list(
          log_level = "INFO",
          save_logs = TRUE,
          log_file = "training.log"
        )
      )
    }
  )
)

# 全局配置实例
GLOBAL_CONFIG <- ProjectConfig$new()

#' 获取配置值（便捷函数）
#' @param key 配置键名
#' @return 配置值
get_config <- function(key) {
  GLOBAL_CONFIG$get(key)
}

#' 设置配置值（便捷函数）
#' @param key 配置键名
#' @param value 配置值
set_config <- function(key, value) {
  GLOBAL_CONFIG$set(key, value)
}

#' 显示配置（便捷函数）
show_config <- function() {
  GLOBAL_CONFIG$show_config()
}

# 预定义的配置模板
CONFIG_TEMPLATES <- list(
  
  # 快速训练配置
  fast_training = list(
    training = list(
      epochs = 10,
      batch_size = 64,
      learning_rate = 0.01
    )
  ),
  
  # 高质量训练配置
  high_quality = list(
    training = list(
      epochs = 100,
      batch_size = 16,
      learning_rate = 0.0001,
      patience = 20
    )
  ),
  
  # GPU优化配置
  gpu_optimized = list(
    system = list(
      gpu_memory_growth = TRUE,
      mixed_precision = TRUE
    ),
    training = list(
      batch_size = 128
    )
  ),
  
  # 内存优化配置
  memory_optimized = list(
    training = list(
      batch_size = 8,
      validation_split = 0.1
    ),
    system = list(
      num_workers = 1
    )
  )
)

#' 应用配置模板
#' @param template_name 模板名称
apply_config_template <- function(template_name) {
  if (template_name %in% names(CONFIG_TEMPLATES)) {
    template <- CONFIG_TEMPLATES[[template_name]]
    
    # 递归更新配置
    update_config_recursive <- function(config, updates) {
      for (key in names(updates)) {
        if (is.list(updates[[key]]) && key %in% names(config)) {
          update_config_recursive(config[[key]], updates[[key]])
        } else {
          config[[key]] <- updates[[key]]
        }
      }
    }
    
    update_config_recursive(GLOBAL_CONFIG$get_all(), template)
    cat("已应用配置模板:", template_name, "\n")
    GLOBAL_CONFIG$show_config()
  } else {
    cat("可用的配置模板:\n")
    cat(paste("  -", names(CONFIG_TEMPLATES), collapse = "\n"), "\n")
  }
}

#' 创建自定义配置
#' @param config_name 配置名称
#' @param config_values 配置值
create_custom_config <- function(config_name, config_values) {
  CONFIG_TEMPLATES[[config_name]] <<- config_values
  cat("已创建自定义配置模板:", config_name, "\n")
}

# 显示帮助信息
if (interactive()) {
  cat("=== 项目配置管理 ===\n")
  cat("主要函数:\n")
  cat("  show_config() - 显示当前配置\n")
  cat("  get_config('key') - 获取配置值\n")
  cat("  set_config('key', value) - 设置配置值\n")
  cat("  apply_config_template('name') - 应用配置模板\n\n")
  
  cat("可用的配置模板:\n")
  cat("  - fast_training: 快速训练\n")
  cat("  - high_quality: 高质量训练\n")
  cat("  - gpu_optimized: GPU优化\n")
  cat("  - memory_optimized: 内存优化\n\n")
  
  cat("示例:\n")
  cat("  apply_config_template('fast_training')\n")
  cat("  set_config('training.epochs', 50)\n")
  cat("  show_config()\n")
}
