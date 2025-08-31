# R语言CNN实现项目

## 项目简介
本项目使用R语言实现了卷积神经网络(CNN)，包含完整的数据管理、模型训练、checkpoints管理和可视化功能。

## 功能特性
- 📊 自动下载公开数据集（CSV格式）
- 🧠 模块化CNN架构设计
- 💾 智能checkpoints管理
- 📈 训练过程可视化
- 🔧 模块化代码结构，易于维护和扩展

## 文件结构
```
├── data_manager.R          # 数据管理模块
├── cnn_model.R            # CNN模型定义
├── training.R             # 训练逻辑和checkpoints管理
├── visualization.R        # 可视化模块
├── main.R                 # 主程序入口
├── requirements.txt       # 依赖包列表
└── README.md             # 项目说明
```

## 安装要求
- R 4.0.0 或更高版本
- 以下R包：
  - keras
  - tensorflow
  - dplyr
  - ggplot2
  - caret
  - readr

## 快速开始

### 1. 安装依赖
```r
# 安装必要的包
source("requirements.txt")
```

### 2. 运行项目
```r
# 运行主程序
source("main.R")
```

## 使用方法

### 数据管理
- 自动下载MNIST数据集到本地
- 支持CSV格式数据加载
- 数据预处理和标准化

### 模型训练
- 可配置的训练参数
- 自动保存checkpoints
- 训练过程监控

### 可视化
- 训练损失曲线
- 准确率变化图
- 模型性能分析

## 配置说明
在`main.R`中可以调整以下参数：
- 学习率
- 批次大小
- 训练轮数
- 模型保存路径

## 注意事项
- 首次运行会自动下载数据集，请确保网络连接正常
- 建议使用GPU加速训练（如果可用）
- checkpoints会自动保存在`checkpoints/`目录下

## 许可证
MIT License
