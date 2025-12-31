# 🤖 AI 秘書系統

一個基於 Telegram 的系統化決策助手，幫助你建立不依賴英雄主義的個人系統。

## ✨ 功能特色

- 🏗️ **任務分類**：自動識別 Build/Leverage/Maintain/Noise
- 📊 **效能追蹤**：每日統計與每週回顧
- 🤖 **多 AI 支援**：Gemini / Claude / OpenAI
- 💰 **成本優化**：優先使用免費的 Gemini API
- 📱 **Telegram 整合**：無需公網 IP，使用 Polling 模式

## 🚀 快速開始

### 1. 環境準備
```bash
# 克隆專案
git clone <your-repo-url>
cd ai-secretary

# 建立虛擬環境
python -m venv venv

# 啟動虛擬環境（Windows）
.\venv\Scripts\Activate.ps1

# 安裝依賴
pip install -r requirements.txt
```

### 2. 配置

複製 `.env.example` 為 `.env` 並填入你的 API Keys：
```env
TELEGRAM_BOT_TOKEN=你的_Token
GOOGLE_API_KEY=你的_Key
AI_PROVIDER=gemini
```

### 3. 啟動
```bash
python main.py
```

## 📖 使用指南

### 基本指令

- `/start` - 開始使用
- `/help` - 查看幫助
- `/stats` - 今日效能統計
- `/review` - 每週系統回顧

### 任務分類系統

| 類型 | 說明 | 範例 |
|------|------|------|
| 🏗️ Build | 建立新系統 | 開發自動化工作流程 |
| 📈 Leverage | 放大既有系統 | 優化現有流程 |
| 🔧 Maintain | 維持運作 | 日常維護任務 |
| 🌫️ Noise | 雜訊行為 | 無明確產出的活動 |

## 💰 成本說明

### Gemini（推薦）
- **免費額度**：1,500 次/天
- **成本**：$0/月

### Claude
- **Haiku**：~$1/月
- **Sonnet**：~$3/月

### OpenAI
- **GPT-4o-mini**：~$0.15/月
- **GPT-4o**：~$2.40/月

## 🔧 進階配置

### 切換 AI 提供商

編輯 `.env` 文件：
```env
AI_PROVIDER=claude  # gemini / claude / openai
```

### 調整模型

編輯 `config.py` 中的 `MODELS` 配置。

## 📊 資料庫

使用 SQLite 儲存任務記錄：
- 位置：`secretary.db`
- 備份：定期複製資料庫文件

## 🤝 貢獻

歡迎提交 Issue 和 Pull Request！

## 📄 授權

MIT License

## 🙏 致謝

- Telegram Bot API
- Google Gemini
- Anthropic Claude
- OpenAI GPT