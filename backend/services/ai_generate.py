from time import monotonic

from openai import OpenAI, RateLimitError

from util.config import Env

ai = OpenAI(api_key=Env.OPENAI_API_KEY)
_QUOTA_ERROR_CODES = {"credit_balance_exhausted", "insufficient_quota"}
_quota_retry_at = 0.0

def ask_AI(question: str) -> str:
    response = ai.chat.completions.create(
        model="gpt-4.1-mini",
        messages=[
            {"role": "system", "content": "你是一名台灣股票分析師。請摘要並簡潔分析。(約100字)"},
            {"role": "user", "content": question}
        ],
        max_completion_tokens=10000,
    )
    text = response.choices[0].message.content
    return text


def get_stock_ai_insight(question: str) -> dict[str, str | None]:
    global _quota_retry_at

    if monotonic() >= _quota_retry_at:
        try:
            return {"ai_insight": ask_AI(question)}
        except RateLimitError as error:
            if error.code not in _QUOTA_ERROR_CODES and error.type not in _QUOTA_ERROR_CODES:
                raise
            _quota_retry_at = monotonic() + 60

    return {"ai_insight": "AI 額度不足", "ai_insight_status": "quota_exhausted"}
