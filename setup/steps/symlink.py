import os
import time

from domain.config import Symlink
from result import Err, Ok, Result


def is_symlink_correct(symlink: Symlink) -> bool:
    dst = symlink.dst.expanduser()
    src = symlink.src.expanduser()
    return dst.is_symlink() and dst.resolve() == src.resolve()


def perform_symlink(symlink: Symlink) -> Result[None, str]:
    src = symlink.src.expanduser()
    dst = symlink.dst.expanduser()
    try:
        if is_symlink_correct(symlink):
            return Ok(None)

        if dst.is_symlink():
            dst.unlink()
        elif dst.exists():
            dst.rename(dst.with_name(f"{dst.name}.bak-{int(time.time())}"))

        dst.parent.mkdir(parents=True, exist_ok=True)
        os.symlink(src, dst)
        return Ok(None)
    except Exception as e:
        return Err(f"Error creating symlink {symlink}: {e}")
