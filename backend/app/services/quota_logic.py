from datetime import datetime, timezone, timedelta
from app.models.quota import Quota


def next_utc_midnight(now: datetime) -> datetime:
    tomorrow = (now + timedelta(days=1)).date()
    return datetime(tomorrow.year, tomorrow.month, tomorrow.day, tzinfo=timezone.utc)


def normalize_daily(quota: Quota, now: datetime) -> None:
    if quota.daily_reset_at is None:
        quota.daily_reset_at = next_utc_midnight(now)
    if quota.daily_reset_at and now >= quota.daily_reset_at:
        quota.daily_used = 0
        quota.daily_reset_at = next_utc_midnight(now)


def can_generate(quota: Quota, is_premium: bool, now: datetime) -> tuple[bool, str]:
    normalize_daily(quota, now)

    if is_premium and quota.premium_mode == 'immediate':
        left = quota.premium_remaining or 0
        return (left > 0, f'Premium immediate left: {left}')

    if is_premium and quota.premium_mode == 'daily':
        left = max(0, 5 - quota.daily_used)
        return (left > 0, f'Premium daily left today: {left}')

    free_left = max(0, quota.free_total - quota.free_used)
    return (free_left > 0, f'Free left: {free_left}')


def consume(quota: Quota, is_premium: bool, now: datetime) -> None:
    normalize_daily(quota, now)

    if is_premium and quota.premium_mode == 'immediate':
        left = quota.premium_remaining or 0
        if left <= 0:
            raise ValueError('No premium generations left')
        quota.premium_remaining = left - 1
        return

    if is_premium and quota.premium_mode == 'daily':
        if quota.daily_used >= 5:
            raise ValueError('Daily limit reached')
        quota.daily_used += 1
        return

    if quota.free_used >= quota.free_total:
        raise ValueError('Free limit reached')
    quota.free_used += 1
