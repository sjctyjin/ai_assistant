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
    def generate_response(self, message: str, conversation_history: List[Dict] = None) -> str:
        """生成回應"""
        pass

    @abstractmethod
    def generate_review(self, prompt: str) -> str:
        """生成回顧報告"""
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
        self.chats = {}  # 儲存用戶對話

    def generate_response(self, message: str, user_id: int = None) -> str:
        try:
            # 獲取或建立對話
            if user_id not in self.chats:
                self.chats[user_id] = self.chat_model.start_chat(history=[])

            chat = self.chats[user_id]
            response = chat.send_message(message)

            # 限制對話歷史長度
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
        self.conversations = {}  # 儲存用戶對話歷史

    def generate_response(self, message: str, user_id: int = None) -> str:
        try:
            # 獲取或初始化對話歷史
            if user_id not in self.conversations:
                self.conversations[user_id] = []

            conversation = self.conversations[user_id]
            conversation.append({"role": "user", "content": message})

            # 限制對話歷史長度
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

            # 限制對話歷史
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
        """根據配置建立對應的 AI 處理器"""
        if Config.AI_PROVIDER == AIProvider.GEMINI:
            return GeminiHandler()
        elif Config.AI_PROVIDER == AIProvider.CLAUDE:
            return ClaudeHandler()
        elif Config.AI_PROVIDER == AIProvider.OPENAI:
            return OpenAIHandler()
        else:
            raise ValueError(f"不支援的 AI 提供商: {Config.AI_PROVIDER}")