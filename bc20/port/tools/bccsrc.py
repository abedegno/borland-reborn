"""The text of a source of ../bcc/src as BCC.EXE is compiled: the parts for the IDE's copy of the
compiler (#ifdef IDE, IDE_GATHERED, BCX) left out."""
import re

ONLY_IDE = {"IDE", "IDE_GATHERED", "BCX"}


def read(path):
    out, on = [], []        # on: for each open #if, whether its present part is BCC.EXE's
    for line in path.read_text(encoding="latin1").splitlines(True):
        m = re.match(r"\s*#\s*(ifdef|ifndef|if|else|elif|endif)\b\s*(\w*)", line)
        if m and m[1] in ("ifdef", "ifndef", "if"):
            on.append([m[1] == "ifndef", True] if m[2] in ONLY_IDE and m[1] != "if" else [True, False])
            if on[-1][1]:
                continue
        elif m and on and on[-1][1]:
            if m[1] == "else":
                on[-1][0] = not on[-1][0]
            elif m[1] == "endif":
                on.pop()
            continue
        elif m and m[1] == "endif" and on:
            on.pop()
            if all(x[0] for x in on):
                out.append(line)
            continue
        if all(x[0] for x in on):
            out.append(line)
    text = "".join(out)
    # macros that stand for the head of a function: #define NODE_PART static unsigned int near
    word = r"(?:static|near|far|pascal|cdecl|int|unsigned|void|long|char)"
    for name, meaning in re.findall(rf"^#define (\w+)[ \t]+({word}(?:[ \t]+{word})*)[ \t]*(?:/\*.*)?$", text, re.M):
        text = re.sub(rf"^(?!#).*\b{name}\b.*$", lambda m: re.sub(rf"\b{name}\b", meaning, m[0]), text, flags=re.M)
    return text
