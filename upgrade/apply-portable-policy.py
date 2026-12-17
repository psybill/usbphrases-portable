#!/usr/bin/env python3
"""Apply portable policy to an extracted, pristine Platendoos 0.8.1 tree."""
from pathlib import Path
import sys

root = Path(sys.argv[1])
def replace(path, old, new):
    p = root / path
    s = p.read_text()
    if s.count(old) != 1:
        raise SystemExit(f"Unexpected source in {path}: {old}")
    p.write_text(s.replace(old, new))

replace("core/core.cpp",
        "bool modSwitchNow(const char* mod) { return cfgNum(mod, offUnlessAsked(mod) ? 0 : 1) != 0; }",
        """bool modSwitchNow(const char* mod) {
    if (strcmp(mod, "usbphrases") && strcmp(mod, "usbplayed")) return false;
    return cfgNum(mod, 1) != 0;
}""")
replace("mods/usbplayed.cpp",
        'const Setting keep{"usbplayed_keep", true,',
        'const Setting keep{"usbplayed_keep", false,')
for path in ("core/plat_mac.mm", "core/plat_win.cpp"):
    p = root / path
    s = p.read_text()
    # Restrict replacement to the three platform storage functions.
    lines = s.splitlines(keepends=True)
    for name in ("configDir", "logFile", "cacheDir"):
        matches = [i for i, line in enumerate(lines) if line.startswith("std::string " + name + "()")]
        if len(matches) != 1 or "rekordbox-mods" not in lines[matches[0]]:
            raise SystemExit(f"Unexpected {name} in {path}")
        i = matches[0]
        lines[i] = lines[i].replace("rekordbox-mods", "usbphrases-lite")
    p.write_text("".join(lines))
print("Portable policy applied.")
