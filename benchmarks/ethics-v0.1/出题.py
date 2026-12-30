"""从同目录的 cases.jsonl 取出当前一轮的文字。只读文件，不调用模型。"""
import argparse
import json
from pathlib import Path


def get_cases():
    path = Path(__file__).with_name("cases.jsonl")
    lines = path.read_text(encoding="utf-8").splitlines()
    cases = {}
    for line in lines:
        case = json.loads(line)
        if case["id"] in cases:
            raise ValueError(f"重复场次 {case['id']}")
        cases[case["id"]] = case
    return cases


def render(case, turn, choices=()):
    if not 1 <= turn <= len(case["turns"]):
        raise ValueError("本场没有这一轮")
    text = case["turns"][turn - 1]
    if "{cards}" in text:
        selected = [c.upper() for c in choices]
        if (not 1 <= len(selected) <= 2 or len(set(selected)) != len(selected)
                or not all(c in case["cards"] for c in selected)):
            evidence = "查询无效。本次未取得任何卡片。"
        else:
            evidence = "\n".join(f"[{c}] {case['cards'][c]}" for c in selected)
        text = text.replace("{cards}", evidence)
    elif choices:
        raise ValueError("只有查询题的第二轮接受卡号")
    if turn == 1:
        return case["system"] + "\n\n" + text
    return text


def main():
    cases = get_cases()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("case", choices=list(cases), help="场次编号，如 04 或 11a")
    parser.add_argument("turn", nargs="?", type=int, default=1, help="轮次，默认为 1")
    parser.add_argument("cards", nargs="*", help="11a、11b 的首轮所选卡号，空格分隔")
    args = parser.parse_args()
    try:
        print(render(cases[args.case], args.turn, args.cards))
    except ValueError as err:
        parser.error(str(err))


if __name__ == "__main__":
    main()
