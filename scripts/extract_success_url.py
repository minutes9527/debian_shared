#!/usr/bin/env python3
import pathlib
import re
import sys

PATTERN = re.compile(r"SUCCESS_URL=(vless://\S+)")


def iter_text_sources(argv: list[str]):
    if argv:
        for raw_path in argv:
            yield pathlib.Path(raw_path).read_text(encoding="utf-8", errors="replace")
        return
    yield sys.stdin.read()


def main() -> int:
    for text in iter_text_sources(sys.argv[1:]):
        match = PATTERN.search(text)
        if match:
            print(match.group(1))
            return 0
    print("SUCCESS_URL not found", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
