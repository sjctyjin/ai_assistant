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
        """同步初始化資料庫（只在啟動時執行一次）"""
        import sqlite3
        try:
            conn = sqlite3.connect(self.db_path)
            cursor = conn.cursor()

            # 建立任務表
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

            # 建立索引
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

            # 補齊缺少的類型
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