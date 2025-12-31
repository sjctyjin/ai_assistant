import logging
from typing import Dict

logger = logging.getLogger(__name__)


def classify_task(ai_response: str) -> str:
    """
    從 AI 回應中提取任務分類

    Args:
        ai_response: AI 的回應文本

    Returns:
        任務類型：Build / Leverage / Maintain / Noise
    """
    if "[BUILD]" in ai_response:
        return "Build"
    elif "[LEVERAGE]" in ai_response:
        return "Leverage"
    elif "[MAINTAIN]" in ai_response:
        return "Maintain"
    else:
        return "Noise"


def format_stats_message(stats: Dict[str, int]) -> str:
    """
    格式化統計訊息

    Args:
        stats: 任務統計字典

    Returns:
        格式化後的訊息文本
    """
    total = sum(stats.values())

    if total == 0:
        return "📊 今天還沒有任務記錄\n\n開始對話來建立你的系統！"

    # 計算百分比
    build_pct = (stats['Build'] / total * 100) if total > 0 else 0
    leverage_pct = (stats['Leverage'] / total * 100) if total > 0 else 0
    maintain_pct = (stats['Maintain'] / total * 100) if total > 0 else 0
    noise_pct = (stats['Noise'] / total * 100) if total > 0 else 0

    # 警告標誌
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