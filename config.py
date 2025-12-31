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
            "chat": "gemini-1.5-flash-latest",  # ✅ 正確
            "review": "gemini-1.5-pro-latest"  # ✅ 正確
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
    MAX_CONVERSATION_LENGTH = 10  # 保留的對話輪數
    MAX_TOKENS = 1000  # 單次回應最大 token 數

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

        # 根據選擇的 AI 提供商檢查對應的 API Key
        if cls.AI_PROVIDER == AIProvider.GEMINI and not cls.GOOGLE_API_KEY:
            raise ValueError("未設定 GOOGLE_API_KEY")
        elif cls.AI_PROVIDER == AIProvider.CLAUDE and not cls.ANTHROPIC_API_KEY:
            raise ValueError("未設定 ANTHROPIC_API_KEY")
        elif cls.AI_PROVIDER == AIProvider.OPENAI and not cls.OPENAI_API_KEY:
            raise ValueError("未設定 OPENAI_API_KEY")

    @classmethod
    def get_chat_model(cls):
        """獲取聊天模型名稱"""
        return cls.MODELS[cls.AI_PROVIDER]["chat"]

    @classmethod
    def get_review_model(cls):
        """獲取回顧模型名稱"""
        return cls.MODELS[cls.AI_PROVIDER]["review"]