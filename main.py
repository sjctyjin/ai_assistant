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

# 設定日誌
logging.basicConfig(
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    level=getattr(logging, Config.LOG_LEVEL)
)
logger = logging.getLogger(__name__)

# 初始化
db = TaskDatabase()
ai_handler = AIHandlerFactory.create_handler()


async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """處理 /start 指令"""
    await update.message.reply_text(
        format_welcome_message(),
        parse_mode=ParseMode.MARKDOWN
    )


async def help_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """處理 /help 指令"""
    await update.message.reply_text(
        format_help_message(),
        parse_mode=ParseMode.MARKDOWN
    )


async def stats_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """處理 /stats 指令 - 顯示今日統計"""
    user_id = update.effective_user.id
    stats = await db.get_daily_stats(user_id)

    await update.message.reply_text(
        format_stats_message(stats),
        parse_mode=ParseMode.MARKDOWN
    )


async def review_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """處理 /review 指令 - 生成每週回顧"""
    user_id = update.effective_user.id

    await update.message.reply_text("🔍 正在分析本週任務...")

    # 獲取過去 7 天的任務
    tasks = await db.get_recent_tasks(user_id, days=7)

    if not tasks:
        await update.message.reply_text("本週還沒有任務記錄")
        return

    # 準備摘要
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
    """處理一般訊息"""
    user_id = update.effective_user.id
    user_message = update.message.text

    # 顯示輸入中狀態
    await update.message.chat.send_action("typing")

    try:
        # 呼叫 AI 生成回應
        ai_response = ai_handler.generate_response(user_message, user_id)

        # 分類任務
        task_type = classify_task(ai_response)

        # 儲存到資料庫
        await db.save_task(user_id, user_message, ai_response, task_type)

        # 建立互動按鈕
        keyboard = [
            [
                InlineKeyboardButton("📊 今日統計", callback_data="stats"),
                InlineKeyboardButton("📋 週回顧", callback_data="review")
            ]
        ]
        reply_markup = InlineKeyboardMarkup(keyboard)

        # 回覆訊息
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
    """處理按鈕回調"""
    query = update.callback_query
    await query.answer()

    # 建立假的 update 物件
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
    """全域錯誤處理"""
    logger.error(f"Update {update} caused error {context.error}")


def main():
    """啟動 Bot"""
    # 驗證配置
    try:
        Config.validate()
    except ValueError as e:
        logger.error(f"配置錯誤: {e}")
        print(f"❌ 配置錯誤: {e}")
        print("請檢查 .env 文件中的配置")
        return

    # 建立應用
    application = Application.builder().token(
        Config.TELEGRAM_BOT_TOKEN
    ).build()

    # 註冊處理器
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

    # 顯示啟動資訊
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

    # 啟動 Bot
    application.run_polling(allowed_updates=Update.ALL_TYPES)


if __name__ == "__main__":
    main()