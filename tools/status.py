"""Read-only check of Raid Rundown: prints OK or ACTION per item. Run: python tools/status.py"""
import re
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
SOURCE = HERE / "RaidRundown"
CLIENT = Path(r"C:\Program Files (x86)\World of Warcraft\_forever_")
DBM = CLIENT / "Interface/AddOns/DBM-Raids-Forever"
FACTS = {"HyjalSummit": 13, "BarrowDeeps": 9}  # boss files DBM had when Data.lua was written


def report(ok, name, detail):
    print(f"{'OK' if ok else 'ACTION':<8}{name}: {detail}")
    return ok


def interface(folder):
    text = next(folder.glob("*.toc")).read_text(encoding="utf-8-sig")
    return re.search(r"## Interface:\s*(\d+)", text)[1]


def main():
    ok = []
    tests = subprocess.run(["luajit", "tests/run.lua"], cwd=HERE, capture_output=True, text=True)
    lines = tests.stdout.strip().splitlines()
    ok.append(report(tests.returncode == 0, "tests", lines[-1] if lines else tests.stderr.strip()))

    installed = CLIENT / "Interface/AddOns/RaidRundown"
    files = {p.name: p.read_bytes() for p in SOURCE.iterdir()}
    current = installed.is_dir() and {p.name: p.read_bytes() for p in installed.iterdir()} == files
    ok.append(report(current, "installed copy", "matches" if current else "missing or different: copy RaidRundown/ with the game closed"))

    if DBM.is_dir():
        ours, theirs = interface(SOURCE), interface(DBM)
        ok.append(report(ours == theirs, "game interface", ours if ours == theirs else f"{ours}, but DBM uses {theirs}"))
        found = {d: sum("Trash" not in p.name for p in (DBM / d).glob("*.lua")) for d in FACTS}
        folders = {p.name for p in DBM.iterdir() if p.is_dir()}
        new = folders - set(FACTS)
        same = found == FACTS and not new
        ok.append(report(same, "raids and bosses", "none added" if same else f"DBM now has {found} {sorted(new)}: add the new ones"))

    dirty = subprocess.run(["git", "status", "--porcelain"], cwd=HERE, capture_output=True, text=True).stdout.strip()
    ok.append(report(not dirty, "git", "clean" if not dirty else "uncommitted changes"))
    date = re.search(r"checked (\d{4}-\d\d-\d\d)", (SOURCE / "Data.lua").read_text(encoding="utf-8"))[1]
    print(f"{'INFO':<8}boss notes last checked {date}; hotfixes to boss abilities can't be detected from here")
    print("Everything is up to date." if all(ok) else "Work through the ACTION lines.")


if __name__ == "__main__":
    main()
