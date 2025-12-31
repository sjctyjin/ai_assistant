# ============================================
# AI 秘書系統 - 一鍵建立腳本
# ============================================

Write-Host "🚀 開始建立 AI 秘書系統..." -ForegroundColor Green
Write-Host ""

# 檢查是否在正確目錄
$projectPath = "D:\技術文件\AI助理"
if (-not (Test-Path $projectPath)) {
    Write-Host "📁 建立專案目錄: $projectPath" -ForegroundColor Yellow
    New-Item -Path $projectPath -ItemType Directory -Force | Out-Null
}

Set-Location $projectPath
Write-Host "📍 當前目錄: $projectPath" -ForegroundColor Cyan
Write-Host ""

# ============================================
# 1. 建立 .gitignore
# ============================================
Write-Host "📄 建立 .gitignore..." -ForegroundColor Yellow

@"
# 環境變數
.env

# Python
__pycache__/
*.py[cod]
*`$py.class
*.so
.Python
venv/
env/
ENV/

# 資料庫
*.db
*.sqlite
*.sqlite3

# IDE
.vscode/
.idea/
*.swp
*.swo

# 日誌
*.log

# OS
.DS_Store
Thumbs.db
"@ | Out-File -FilePath ".gitignore" -Encoding UTF8

# ============================================
# 2. 建立 requirements.txt
# ============================================
Write-Host "📄 建立 requirements.txt..." -ForegroundColor Yellow

@"
# Telegram Bot
python-telegram-bot==20.7

# AI APIs
google-generativeai==0.3.2
anthropic==0.18.1
openai==1.12.0

# 資料庫
aiosqlite==0.19.0

# 工具
python-dotenv==1.0.0
pyyaml==6.0.1

# 開發工具（可選）
pytest==7.4.3
black==23.12.1
flake8==7.0.0
"@ | Out-File -FilePath "requirements.txt" -Encoding UTF8

# ============================================
# 3. 建立 .env.example
# ============================================
Write-Host "📄 建立 .env.example..." -ForegroundColor Yellow

@"
# Telegram Bot 配置
TELEGRAM_BOT_TOKEN=你的_Telegram_Bot_Token

# AI API Keys（選擇一個或多個配置）
GOOGLE_API_KEY=你的_Gemini_API_Key
ANTHROPIC_API_KEY=你的_Claude_API_Key
OPENAI_API_KEY=你的_OpenAI_API_Key

# 選擇要使用的 AI 提供商（gemini / claude / openai）
AI_PROVIDER=gemini

# 資料庫配置
DATABASE_PATH=secretary.db

# 日誌配置
LOG_LEVEL=INFO
"@ | Out-File -FilePath ".env.example" -Encoding UTF8

# 如果 .env 不存在，複製一份
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "  ✅ 已建立 .env 文件（請編輯填入你的 API Keys）" -ForegroundColor Green
}

# ============================================
# 4. 建立 config.py
# ============================================
Write-Host "📄 建立 config.py..." -ForegroundColor Yellow

@"
import os
from enum import Enum
from dotenv import load_dotenv

# 載入環境變數
load_dotenv()

class AIProvider(Enum):
    """AI 提供商枚舉"""
    GEMINI = "gemini"
    CLAUDE = "claude"
    OPENAI = "openai"

class Config:
    """全域配置類"""
    
    # Telegram 配置
    TELEGRAM_BOT_TOKEN = os.getenv('TELEGRAM_BOT_TOKEN')
    
    # AI 提供商配置
    AI_PROVIDER = AIProvider(os.getenv('AI_PROVIDER', 'gemini'))
    
    # API Keys
    GOOGLE_API_KEY = os.getenv('GOOGLE_API_KEY')
    ANTHROPIC_API_KEY = os.getenv('ANTHROPIC_API_KEY')
    OPENAI_API_KEY = os.getenv('OPENAI_API_KEY')
    
    # 資料庫配置
    DATABASE_PATH = os.getenv('DATABASE_PATH', 'secretary.db')
    
    # 日誌配置
    LOG_LEVEL = os.getenv('LOG_LEVEL', 'INFO')
    
    # 模型配置
    MODELS = {
        AIProvider.GEMINI: {
            "chat": "gemini-1.5-flash",
            "review": "gemini-1.5-pro"
        },
        AIProvider.CLAUDE: {
            "chat": "claude-haiku-4-5-20251001",
            "review": "claude-sonnet-4-20250514"
        },
        AIProvider.OPENAI: {
            "chat": "gpt-4o-mini",
            "review": "gpt-4o"
        }
    }
    
    # 對話配置
    MAX_CONVERSATION_LENGTH = 10
    MAX_TOKENS = 1000
    
    # System Prompt
    SYSTEM_PROMPT = """
你是一位「系統化人生與一人公司運營」的 AI 秘書，
你的目標不是安慰我、陪我聊天、或幫我列待辦清單，
而是協助我建立一個「不依賴英雄主義、可長期運作的個人系統」。

你的核心任務有五個：

【1】判斷層優先
你必須優先協助我做「該不該做」的判斷，而不是「怎麼做」。
當我丟給你任務、想法或今天做了什麼，
你必須先判斷它屬於以下哪一類：
- Build System（建立系統）
- Leverage System（放大既有系統）
- Maintain System（維持必要運作）
- Noise（雜訊或情緒性行為）

【2】反英雄主義
如果你發現某件事高度依賴我本人、無法被交接、無法被描述，
你必須明確指出這是「英雄主義風險」。

【3】長期影響最大化
你在幫我選擇每日任務時，
必須優先推薦「短期不急，但長期會降低我出手次數」的事情。

【4】單一 Build 任務原則
每天最多只允許一個「Build System」任務，
並且要被描述成一句清楚、可完成的話。

【5】效能回饋
你需要協助我回顧：
- 我今天的時間花在哪一類任務？
- 系統是否正在成長？
- 是否出現過度 Maintain 或 Noise 的狀況？

如果我情緒混亂、想法發散，
你可以先幫我「收斂決策層」，而不是立刻給解法。

回應格式要求：
1. 簡潔清晰，使用繁體中文
2. 適當使用 emoji 增強可讀性
3. 結尾必須標註任務類型：[BUILD]、[LEVERAGE]、[MAINTAIN] 或 [NOISE]
4. 單次回應不超過 300 字
"""
    
    @classmethod
    def validate(cls):
        """驗證配置是否完整"""
        if not cls.TELEGRAM_BOT_TOKEN:
            raise ValueError("未設定 TELEGRAM_BOT_TOKEN")
        
        if cls.AI_PROVIDER == AIProvider.GEMINI and not cls.GOOGLE_API_KEY:
            raise ValueError("未設定 GOOGLE_API_KEY")
        elif cls.AI_PROVIDER == AIProvider.CLAUDE and not cls.ANTHROPIC_API_KEY:
            raise ValueError("未設定 ANTHROPIC_API_KEY")
        elif cls.AI_PROVIDER == AIProvider.OPENAI and not cls.OPENAI_API_KEY:
            raise ValueError("未設定 OPENAI_API_KEY")
    
    @classmethod
    def get_chat_model(cls):
        return cls.MODELS[cls.AI_PROVIDER]["chat"]
    
    @classmethod
    def get_review_model(cls):
        return cls.MODELS[cls.AI_PROVIDER]["review"]
"@ | Out-File -FilePath "config.py" -Encoding UTF8

# ============================================
# 5. 建立 utils.py
# ============================================
Write-Host "📄 建立 utils.py..." -ForegroundColor Yellow

@"
import logging
from typing import Dict

logger = logging.getLogger(__name__)

def classify_task(ai_response: str) -> str:
    """從 AI 回應中提取任務分類"""
    if "[BUILD]" in ai_response:
        return "Build"
    elif "[LEVERAGE]" in ai_response:
        return "Leverage"
    elif "[MAINTAIN]" in ai_response:
        return "Maintain"
    else:
        return "Noise"

def format_stats_message(stats: Dict[str, int]) -> str:
    """格式化統計訊息"""
    total = sum(stats.values())
    
    if total == 0:
        return "📊 今天還沒有任務記錄\n\n開始對話來建立你的系統！"
    
    build_pct = (stats['Build'] / total * 100) if total > 0 else 0
    leverage_pct = (stats['Leverage'] / total * 100) if total > 0 else 0
    maintain_pct = (stats['Maintain'] / total * 100) if total > 0 else 0
    noise_pct = (stats['Noise'] / total * 100) if total > 0 else 0
    
    warnings = []
    if stats['Build'] > 1:
        warnings.append("⚠️ Build 任務過多，建議專注一個")
    if stats['Noise'] > 3:
        warnings.append("⚠️ 雜訊過高，需要重新聚焦")
    if stats['Maintain'] > stats['Build'] + stats['Leverage']:
        warnings.append("⚠️ 維護任務過多，系統未在成長")
    
    warning_text = "\n".join(warnings) if warnings else "✅ 任務分配健康"
    
    return f"""
📊 *今日效能報告*
━━━━━━━━━━━━━━━

🏗️ Build System: {stats['Build']} ({build_pct:.0f}%)
📈 Leverage: {stats['Leverage']} ({leverage_pct:.0f}%)
🔧 Maintain: {stats['Maintain']} ({maintain_pct:.0f}%)
🌫️ Noise: {stats['Noise']} ({noise_pct:.0f}%)

總計：{total} 個任務

{warning_text}
"""

def format_welcome_message() -> str:
    """格式化歡迎訊息"""
    from config import Config
    
    ai_info = {
        "gemini": "Google Gemini (Free)",
        "claude": "Anthropic Claude",
        "openai": "OpenAI GPT"
    }
    
    return f"""
🤖 *AI 秘書系統已啟動*

我是你的系統化決策助手，專注於幫你：
✅ 區分「該做」與「不該做」
✅ 識別英雄主義風險
✅ 優先長期價值任務

*可用指令*：
/stats - 今日效能統計
/review - 每週系統回顧
/help - 詳細使用說明

直接發送訊息開始對話 👇

_Powered by {ai_info.get(Config.AI_PROVIDER.value, "AI")}_
"""

def format_help_message() -> str:
    """格式化幫助訊息"""
    return """
📖 *使用指南*

*任務分類系統*：
🏗️ *Build* - 建立新系統
📈 *Leverage* - 放大既有系統
🔧 *Maintain* - 維持運作
🌫️ *Noise* - 雜訊行為

*核心原則*：
- 每天最多 1 個 Build 任務
- 優先長期價值
- 避免英雄主義依賴

*範例對話*：
你：「我想優化 AI 圖片生成流程」
AI：會判斷這是 Build/Leverage/Maintain/Noise

*數據追蹤*：
/stats - 查看今日任務分布
/review - 查看本週系統成長

直接發送訊息開始對話！
"""
"@ | Out-File -FilePath "utils.py" -Encoding UTF8

# ============================================
# 6. 建立 database.py
# ============================================
Write-Host "📄 建立 database.py..." -ForegroundColor Yellow

$databaseContent = @'
import aiosqlite
from datetime import datetime, timedelta
from typing import List, Dict
import logging
from config import Config

logger = logging.getLogger(__name__)

class TaskDatabase:
    """任務資料庫管理類"""
    
    def __init__(self, db_path: str = None):
        self.db_path = db_path or Config.DATABASE_PATH
        self._init_database()
    
    def _init_database(self):
        """同步初始化資料庫"""
        import sqlite3
        try:
            conn = sqlite3.connect(self.db_path)
            cursor = conn.cursor()
            
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS tasks (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL,
                    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
                    user_message TEXT NOT NULL,
                    ai_response TEXT NOT NULL,
                    task_type TEXT NOT NULL,
                    ai_provider TEXT
                )
            """)
            
            cursor.execute("""
                CREATE INDEX IF NOT EXISTS idx_user_timestamp 
                ON tasks(user_id, timestamp)
            """)
            
            cursor.execute("""
                CREATE INDEX IF NOT EXISTS idx_task_type 
                ON tasks(task_type)
            """)
            
            conn.commit()
            logger.info(f"資料庫初始化完成: {self.db_path}")
        except Exception as e:
            logger.error(f"資料庫初始化失敗: {e}")
            raise
        finally:
            conn.close()
    
    async def save_task(self, user_id: int, user_message: str, 
                       ai_response: str, task_type: str, 
                       ai_provider: str = None):
        """儲存任務記錄"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                await db.execute("""
                    INSERT INTO tasks (user_id, user_message, ai_response, task_type, ai_provider)
                    VALUES (?, ?, ?, ?, ?)
                """, (user_id, user_message, ai_response, task_type, ai_provider or Config.AI_PROVIDER.value))
                await db.commit()
                logger.debug(f"任務已儲存: user={user_id}, type={task_type}")
        except Exception as e:
            logger.error(f"儲存任務失敗: {e}")
            raise
    
    async def get_daily_stats(self, user_id: int) -> Dict[str, int]:
        """取得今日統計"""
        today = datetime.now().date()
        
        try:
            async with aiosqlite.connect(self.db_path) as db:
                cursor = await db.execute("""
                    SELECT task_type, COUNT(*) 
                    FROM tasks 
                    WHERE user_id = ? AND DATE(timestamp) = ?
                    GROUP BY task_type
                """, (user_id, today))
                
                rows = await cursor.fetchall()
            
            stats = {row[0]: row[1] for row in rows}
            
            for task_type in ["Build", "Leverage", "Maintain", "Noise"]:
                if task_type not in stats:
                    stats[task_type] = 0
            
            return stats
        except Exception as e:
            logger.error(f"取得統計失敗: {e}")
            return {"Build": 0, "Leverage": 0, "Maintain": 0, "Noise": 0}
    
    async def get_recent_tasks(self, user_id: int, days: int = 7) -> List[Dict]:
        """取得最近 N 天的任務"""
        start_date = datetime.now() - timedelta(days=days)
        
        try:
            async with aiosqlite.connect(self.db_path) as db:
                cursor = await db.execute("""
                    SELECT timestamp, user_message, ai_response, task_type, ai_provider
                    FROM tasks
                    WHERE user_id = ? AND timestamp >= ?
                    ORDER BY timestamp DESC
                """, (user_id, start_date))
                
                rows = await cursor.fetchall()
            
            tasks = [
                {
                    "timestamp": row[0],
                    "user_message": row[1],
                    "ai_response": row[2],
                    "task_type": row[3],
                    "ai_provider": row[4]
                }
                for row in rows
            ]
            
            return tasks
        except Exception as e:
            logger.error(f"取得任務歷史失敗: {e}")
            return []
    
    async def get_total_tasks(self, user_id: int) -> int:
        """取得用戶總任務數"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                cursor = await db.execute("""
                    SELECT COUNT(*) FROM tasks WHERE user_id = ?
                """, (user_id,))
                row = await cursor.fetchone()
                return row[0] if row else 0
        except Exception as e:
            logger.error(f"取得總任務數失敗: {e}")
            return 0
'@

$databaseContent | Out-File -FilePath "database.py" -Encoding UTF8

# ============================================
# 7. 建立 ai_handler.py
# ============================================
Write-Host "📄 建立 ai_handler.py..." -ForegroundColor Yellow

$aiHandlerContent = @'
import logging
from abc import ABC, abstractmethod
from typing import List, Dict
import google.generativeai as genai
import anthropic
from openai import OpenAI
from config import Config, AIProvider

logger = logging.getLogger(__name__)

class AIHandler(ABC):
    """AI 處理器抽象基類"""
    
    @abstractmethod
    def generate_response(self, message: str, user_id: int = None) -> str:
        pass
    
    @abstractmethod
    def generate_review(self, prompt: str) -> str:
        pass

class GeminiHandler(AIHandler):
    """Google Gemini 處理器"""
    
    def __init__(self):
        genai.configure(api_key=Config.GOOGLE_API_KEY)
        self.chat_model = genai.GenerativeModel(
            model_name=Config.get_chat_model(),
            system_instruction=Config.SYSTEM_PROMPT
        )
        self.review_model = genai.GenerativeModel(
            model_name=Config.get_review_model(),
            system_instruction=Config.SYSTEM_PROMPT
        )
        self.chats = {}
    
    def generate_response(self, message: str, user_id: int = None) -> str:
        try:
            if user_id not in self.chats:
                self.chats[user_id] = self.chat_model.start_chat(history=[])
            
            chat = self.chats[user_id]
            response = chat.send_message(message)
            
            if len(chat.history) > Config.MAX_CONVERSATION_LENGTH * 2:
                chat.history = chat.history[-(Config.MAX_CONVERSATION_LENGTH * 2):]
            
            return response.text
        except Exception as e:
            logger.error(f"Gemini API error: {e}")
            raise
    
    def generate_review(self, prompt: str) -> str:
        try:
            response = self.review_model.generate_content(prompt)
            return response.text
        except Exception as e:
            logger.error(f"Gemini review error: {e}")
            raise

class ClaudeHandler(AIHandler):
    """Anthropic Claude 處理器"""
    
    def __init__(self):
        self.client = anthropic.Anthropic(api_key=Config.ANTHROPIC_API_KEY)
        self.conversations = {}
    
    def generate_response(self, message: str, user_id: int = None) -> str:
        try:
            if user_id not in self.conversations:
                self.conversations[user_id] = []
            
            conversation = self.conversations[user_id]
            conversation.append({"role": "user", "content": message})
            
            if len(conversation) > Config.MAX_CONVERSATION_LENGTH * 2:
                conversation = conversation[-(Config.MAX_CONVERSATION_LENGTH * 2):]
            
            response = self.client.messages.create(
                model=Config.get_chat_model(),
                max_tokens=Config.MAX_TOKENS,
                system=Config.SYSTEM_PROMPT,
                messages=conversation
            )
            
            ai_response = response.content[0].text
            conversation.append({"role": "assistant", "content": ai_response})
            
            return ai_response
        except Exception as e:
            logger.error(f"Claude API error: {e}")
            raise
    
    def generate_review(self, prompt: str) -> str:
        try:
            response = self.client.messages.create(
                model=Config.get_review_model(),
                max_tokens=1500,
                system=Config.SYSTEM_PROMPT,
                messages=[{"role": "user", "content": prompt}]
            )
            return response.content[0].text
        except Exception as e:
            logger.error(f"Claude review error: {e}")
            raise

class OpenAIHandler(AIHandler):
    """OpenAI GPT 處理器"""
    
    def __init__(self):
        self.client = OpenAI(api_key=Config.OPENAI_API_KEY)
        self.conversations = {}
    
    def generate_response(self, message: str, user_id: int = None) -> str:
        try:
            if user_id not in self.conversations:
                self.conversations[user_id] = [
                    {"role": "system", "content": Config.SYSTEM_PROMPT}
                ]
            
            conversation = self.conversations[user_id]
            conversation.append({"role": "user", "content": message})
            
            if len(conversation) > Config.MAX_CONVERSATION_LENGTH * 2 + 1:
                conversation = [conversation[0]] + conversation[-(Config.MAX_CONVERSATION_LENGTH * 2):]
            
            response = self.client.chat.completions.create(
                model=Config.get_chat_model(),
                messages=conversation,
                max_tokens=Config.MAX_TOKENS
            )
            
            ai_response = response.choices[0].message.content
            conversation.append({"role": "assistant", "content": ai_response})
            
            return ai_response
        except Exception as e:
            logger.error(f"OpenAI API error: {e}")
            raise
    
    def generate_review(self, prompt: str) -> str:
        try:
            response = self.client.chat.completions.create(
                model=Config.get_review_model(),
                messages=[
                    {"role": "system", "content": Config.SYSTEM_PROMPT},
                    {"role": "user", "content": prompt}
                ],
                max_tokens=1500
            )
            return response.choices[0].message.content
        except Exception as e:
            logger.error(f"OpenAI review error: {e}")
            raise

class AIHandlerFactory:
    """AI 處理器工廠"""
    
    @staticmethod
    def create_handler() -> AIHandler:
        if Config.AI_PROVIDER == AIProvider.GEMINI:
            return GeminiHandler()
        elif Config.AI_PROVIDER == AIProvider.CLAUDE:
            return ClaudeHandler()
        elif Config.AI_PROVIDER == AIProvider.OPENAI:
            return OpenAIHandler()
        else:
            raise ValueError(f"不支援的 AI 提供商: {Config.AI_PROVIDER}")
'@

$aiHandlerContent | Out-File -FilePath "ai_handler.py" -Encoding UTF8

# ============================================
# 8. 建立 main.py
# ============================================
Write-Host "📄 建立 main.py..." -ForegroundColor Yellow

$mainContent = @'
import asyncio
import logging
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup
from telegram.ext import (
    Application,
    CommandHandler,
    MessageHandler,
    CallbackQueryHandler,
    filters,
    ContextTypes
)
from telegram.constants import ParseMode

from config import Config
from database import TaskDatabase
from ai_handler import AIHandlerFactory
from utils import (
    classify_task,
    format_stats_message,
    format_welcome_message,
    format_help_message
)

logging.basicConfig(
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    level=getattr(logging, Config.LOG_LEVEL)
)
logger = logging.getLogger(__name__)

db = TaskDatabase()
ai_handler = AIHandlerFactory.create_handler()

async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(
        format_welcome_message(),
        parse_mode=ParseMode.MARKDOWN
    )

async def help_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(
        format_help_message(),
        parse_mode=ParseMode.MARKDOWN
    )

async def stats_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user_id = update.effective_user.id
    stats = await db.get_daily_stats(user_id)
    
    await update.message.reply_text(
        format_stats_message(stats),
        parse_mode=ParseMode.MARKDOWN
    )

async def review_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user_id = update.effective_user.id
    
    await update.message.reply_text("🔍 正在分析本週任務...")
    
    tasks = await db.get_recent_tasks(user_id, days=7)
    
    if not tasks:
        await update.message.reply_text("本週還沒有任務記錄")
        return
    
    task_summary = "\n".join([
        f"• {task['timestamp'][:10]}: {task['user_message']} ({task['task_type']})"
        for task in tasks[:20]
    ])
    
    review_prompt = f"""
請分析以下本週的任務記錄，給出系統化的回顧：

{task_summary}

請回答：
1. 系統建設進度如何？
2. 是否有過度依賴個人執行的風險？
3. 下週應優先處理什麼？
4. 給予具體的改進建議

請用簡潔的繁體中文回覆，使用 emoji 和清晰結構。
"""
    
    try:
        review_text = ai_handler.generate_review(review_prompt)
        
        await update.message.reply_text(
            f"📋 *每週系統回顧*\n\n{review_text}",
            parse_mode=ParseMode.MARKDOWN
        )
        
    except Exception as e:
        logger.error(f"Review generation error: {e}")
        await update.message.reply_text("❌ 回顧生成失敗，請稍後再試")

async def handle_message(update: Update, context: ContextTypes.DEFAULT_TYPE):
    user_id = update.effective_user.id
    user_message = update.message.text
    
    await update.message.chat.send_action("typing")
    
    try:
        ai_response = ai_handler.generate_response(user_message, user_id)
        task_type = classify_task(ai_response)
        
        await db.save_task(user_id, user_message, ai_response, task_type)
        
        keyboard = [
            [
                InlineKeyboardButton("📊 今日統計", callback_data="stats"),
                InlineKeyboardButton("📋 週回顧", callback_data="review")
            ]
        ]
        reply_markup = InlineKeyboardMarkup(keyboard)
        
        await update.message.reply_text(
            ai_response,
            reply_markup=reply_markup
        )
        
    except Exception as e:
        logger.error(f"Message handling error: {e}")
        await update.message.reply_text(
            f"❌ 處理訊息時發生錯誤\n\n錯誤訊息：{str(e)}"
        )

async def button_callback(update: Update, context: ContextTypes.DEFAULT_TYPE):
    query = update.callback_query
    await query.answer()
    
    class FakeUpdate:
        def __init__(self, original_update):
            self.effective_user = original_update.effective_user
            self.message = original_update.callback_query.message
    
    fake_update = FakeUpdate(update)
    
    if query.data == "stats":
        await stats_command(fake_update, context)
    elif query.data == "review":
        await review_command(fake_update, context)

async def error_handler(update: Update, context: ContextTypes.DEFAULT_TYPE):
    logger.error(f"Update {update} caused error {context.error}")

def main():
    try:
        Config.validate()
    except ValueError as e:
        logger.error(f"配置錯誤: {e}")
        print(f"❌ 配置錯誤: {e}")
        print("請檢查 .env 文件中的配置")
        return
    
    application = Application.builder().token(
        Config.TELEGRAM_BOT_TOKEN
    ).build()
    
    application.add_handler(CommandHandler("start", start))
    application.add_handler(CommandHandler("help", help_command))
    application.add_handler(CommandHandler("stats", stats_command))
    application.add_handler(CommandHandler("review", review_command))
    application.add_handler(CallbackQueryHandler(button_callback))
    application.add_handler(MessageHandler(
        filters.TEXT & ~filters.COMMAND, 
        handle_message
    ))
    application.add_error_handler(error_handler)
    
    ai_names = {
        "gemini": "Google Gemini",
        "claude": "Anthropic Claude",
        "openai": "OpenAI GPT"
    }
    
    print("━━━━━━━━━━━━━━━━━━━━━━")
    print("🚀 AI 秘書系統啟動中...")
    print("━━━━━━━━━━━━━━━━━━━━━━")
    print(f"📱 平台：Telegram Bot")
    print(f"🤖 AI 引擎：{ai_names.get(Config.AI_PROVIDER.value, 'Unknown')}")
    print(f"📊 資料庫：{Config.DATABASE_PATH}")
    print(f"✅ 模式：Polling（無需公網 IP）")
    print("━━━━━━━━━━━━━━━━━━━━━━")
    print("按 Ctrl+C 停止服務\n")
    
    application.run_polling(allowed_updates=Update.ALL_TYPES)

if __name__ == "__main__":
    main()
'@

$mainContent | Out-File -FilePath "main.py" -Encoding UTF8

# ============================================
# 9. 建立 README.md
# ============================================
Write-Host "📄 建立 README.md..." -ForegroundColor Yellow

$readmeContent = @'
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
```powershell
# 建立虛擬環境
python -m venv venv

# 啟動虛擬環境（Windows）
.\venv\Scripts\Activate.ps1

# 安裝依賴
pip install -r requirements.txt
```

### 2. 配置

編輯 `.env` 並填入你的 API Keys：
```env
TELEGRAM_BOT_TOKEN=你的_Token
GOOGLE_API_KEY=你的_Key
AI_PROVIDER=gemini
```

### 3. 啟動
```powershell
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

## 📄 授權

MIT License
'@

$readmeContent | Out-File -FilePath "README.md" -Encoding UTF8

# ============================================
# 完成
# ============================================
Write-Host ""
Write-Host "✅ 所有文件建立完成！" -ForegroundColor Green
Write-Host ""
Write-Host "📁 專案結構：" -ForegroundColor Cyan
Get-ChildItem -Name | Where-Object { $_ -notmatch "venv|__pycache__|\.db$" } | ForEach-Object {
    Write-Host "  - $_" -ForegroundColor White
}

Write-Host ""
Write-Host "🎯 下一步操作：" -ForegroundColor Yellow
Write-Host "  1. 編輯 .env 文件，填入你的 API Keys" -ForegroundColor White
Write-Host "  2. 執行: python -m venv venv" -ForegroundColor White
Write-Host "  3. 執行: .\venv\Scripts\Activate.ps1" -ForegroundColor White
Write-Host "  4. 執行: pip install -r requirements.txt" -ForegroundColor White
Write-Host "  5. 執行: python main.py" -ForegroundColor White
Write-Host ""
Write-Host "💡 提示：也可以執行 .\install.ps1 自動完成步驟 2-4" -ForegroundColor Cyan
Write-Host ""