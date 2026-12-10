import hashlib
import json
import subprocess
import sys
import time
from dataclasses import asdict, dataclass
from datetime import datetime
from pathlib import Path

RESET = "\033[0m"
BOLD = "\033[1m"
DIM = "\033[2m"
CYAN = "\033[36m"
GREEN = "\033[32m"
YELLOW = "\033[33m"
RED = "\033[31m"
MAGENTA = "\033[35m"
BLUE = "\033[34m"
GRAY = "\033[90m"

# Bright variants for the diamond bar — extra pop.
B_GREEN = "\033[92m"
B_YELLOW = "\033[93m"
B_RED = "\033[91m"

CACHE_MAX_AGE_SECONDS = 5
CACHE_DIR = Path("/tmp/claude-statusline-cache")


@dataclass
class GitStatus:
    branch: str | None = None
    staged: int = 0
    modified: int = 0


def read_payload():
    raw = sys.stdin.read().strip()
    if not raw:
        return {}
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return {}


def get(data, *path, fallback=None):
    current = data
    for key in path:
        if not isinstance(current, dict):
            return fallback
        current = current.get(key)
        if current is None:
            return fallback
    if current is None:
        return fallback
    return current


def compact_dir(path_str):
    if not path_str:
        return "workspace"
    return Path(path_str).name or str(path_str)


def fmt_tokens(n):
    if n is None:
        return "0"
    try:
        n = int(n)
    except (TypeError, ValueError):
        return "0"
    if n >= 1_000_000:
        return f"{n / 1_000_000:.1f}M"
    if n >= 1_000:
        return f"{n / 1_000:.1f}K"
    return str(n)


def fmt_pct(value):
    if value is None:
        return None
    try:
        return int(float(value))
    except (TypeError, ValueError):
        return None


def fmt_duration_ms(ms):
    if ms is None:
        return None
    try:
        total_s = int(float(ms) / 1000)
    except (TypeError, ValueError):
        return None
    if total_s < 0:
        return None
    if total_s < 60:
        return f"{total_s}s"
    h, remainder = divmod(total_s, 3600)
    m, s = divmod(remainder, 60)
    if h:
        return f"{h}h{m}m"
    return f"{m}m{s}s"


def fmt_epoch(epoch):
    if epoch is None:
        return None
    try:
        epoch = int(float(epoch))
    except (TypeError, ValueError):
        return None
    dt = datetime.fromtimestamp(epoch)
    now = datetime.now()
    if dt.date() == now.date():
        return dt.strftime("%H:%M")
    return dt.strftime("%m/%d %H:%M")


# ── Git (cached) ──────────────────────────────────────────────


def cache_path_for(dir_str):
    digest = hashlib.sha1(dir_str.encode()).hexdigest()
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    return CACHE_DIR / f"{digest}.json"


def read_git_status(dir_str):
    cp = cache_path_for(dir_str)
    now = time.time()
    try:
        if cp.exists() and now - cp.stat().st_mtime <= CACHE_MAX_AGE_SECONDS:
            return GitStatus(**json.loads(cp.read_text()))
    except Exception:  # noqa: BLE001, S110
        pass

    result = GitStatus()
    try:
        subprocess.run(
            ["git", "rev-parse", "--git-dir"],
            cwd=dir_str,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=True,
        )
        branch = subprocess.check_output(
            ["git", "branch", "--show-current"],
            cwd=dir_str,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        staged = subprocess.check_output(
            ["git", "diff", "--cached", "--numstat"],
            cwd=dir_str,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        modified = subprocess.check_output(
            ["git", "diff", "--numstat"],
            cwd=dir_str,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        result = GitStatus(
            branch=branch or None,
            staged=len([l for l in staged.splitlines() if l.strip()]),
            modified=len([l for l in modified.splitlines() if l.strip()]),
        )
    except Exception:  # noqa: BLE001, S110
        pass

    try:
        cp.write_text(json.dumps(asdict(result)))
    except Exception:  # noqa: BLE001, S110
        pass
    return result


def diamond_bar(pct, width=10):
    """10 diamond blocks; color follows usage urgency."""
    if pct <= 50:
        color = B_GREEN
    elif pct <= 70:
        color = B_YELLOW
    else:
        color = B_RED
    filled = max(0, min(width, round(pct / 100 * width)))
    return f"{color}{'▱' * filled}{RESET}{GRAY}{'▱' * (width - filled)}{RESET}"


SEP = f" {DIM}·{RESET} "


# ── Line builders ─────────────────────────────────────────────


def build_line1(d):
    """project · git branch · model + ctx window · effort · session id"""
    workspace_dir = get(d, "workspace", "current_dir") or get(d, "cwd")
    project = compact_dir(workspace_dir)
    model = get(d, "model", "display_name") or get(d, "model", "id") or "claude"
    ctx_size = fmt_tokens(get(d, "context_window", "context_window_size"))
    effort = get(d, "effort", "level")
    sid = get(d, "session_id")

    git = read_git_status(workspace_dir) if workspace_dir else GitStatus()
    if git.branch:
        bits = []
        if git.staged:
            bits.append(f"{GREEN}+{git.staged}{RESET}")
        if git.modified:
            bits.append(f"{YELLOW}~{git.modified}{RESET}")
        suffix = f" {''.join(bits)}" if bits else ""
        git_part = f"{git.branch}{suffix}"
    else:
        git_part = f"{DIM}no-git{RESET}"

    model_part = f"{MAGENTA}{model}{RESET}"
    if ctx_size and ctx_size != "0":
        model_part += f" {DIM}{ctx_size}{RESET}"

    effort_val = effort if effort else "—"
    effort_part = f"{DIM}effort{RESET} {effort_val}"

    sid_val = sid[:8] if sid else "—"
    sid_part = f"{DIM}sid{RESET} {sid_val}"

    parts = [
        f"{CYAN}{BOLD}{project}{RESET}",
        git_part,
        model_part,
        effort_part,
        sid_part,
    ]
    return SEP.join(parts)


def build_line2(d):
    """context bar % · in · out · cache read"""
    used_pct = fmt_pct(get(d, "context_window", "used_percentage")) or 0
    cu = get(d, "context_window", "current_usage") or {}

    cu_in = fmt_tokens(cu.get("input_tokens"))
    cu_out = fmt_tokens(cu.get("output_tokens"))
    cu_cache_r = fmt_tokens(cu.get("cache_read_input_tokens"))

    wall_time = fmt_duration_ms(get(d, "cost", "total_duration_ms")) or "0s"
    api_time = fmt_duration_ms(get(d, "cost", "total_api_duration_ms")) or "0s"

    # rate_limits is absent for API-key users and before the first API response.
    five_h_pct = fmt_pct(get(d, "rate_limits", "five_hour", "used_percentage"))
    five_h_reset = fmt_epoch(get(d, "rate_limits", "five_hour", "resets_at"))
    if five_h_pct is None:
        five_h_quota = "—"
    else:
        five_h_quota = f"{five_h_pct}%"
        if five_h_reset:
            five_h_quota += f" {DIM} {five_h_reset}{RESET}"

    parts = [
        f"{diamond_bar(used_pct)} {used_pct}%",
        f"{DIM}in/out{RESET} {cu_in}/{cu_out}",
        f"{DIM}~cache{RESET} {cu_cache_r}",
        f"{DIM}wall/api{RESET} {wall_time}/{api_time}",
        f"{DIM}5h{RESET} {five_h_quota}",
    ]
    return SEP.join(parts)


def main():
    d = read_payload()
    lines = [build_line1(d), build_line2(d)]
    sys.stdout.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
