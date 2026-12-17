from pathlib import Path
import sys
root, previous = map(Path, sys.argv[1:3])
def replace(s, old, new):
    if s.count(old) != 1:
        raise SystemExit("Unexpected source: " + old)
    return s.replace(old, new)
p = root / "tools/win/launcher.cpp"
s = (previous / "tools/win/launcher.cpp").read_text()
s = s.replace("#include <vector>", "#include <vector>\n#include <fstream>")
import re
s = re.sub(r'\bsmall\b', 'smallIcon', s)
s = replace(s, '    std::error_code ec;\n    std::wstring cmd', r'''    std::error_code ec;
    bool phrases = true, played = true, remember = false;
    std::ifstream config(here / L"config.txt");
    if (!config) { fs::remove_all(data, ec); fail(L"Keep config.txt beside the launcher."); }
    std::string line;
    while (std::getline(config, line)) {
        auto pos = line.find('=');
        if (pos == std::string::npos) continue;
        auto trim = [](std::string v) {
            auto a = v.find_first_not_of(" \t\r\n");
            return a == std::string::npos ? std::string() : v.substr(a, v.find_last_not_of(" \t\r\n") - a + 1);
        };
        auto key = trim(line.substr(0, pos)), val = trim(line.substr(pos + 1));
        if (val != "0" && val != "1") continue;
        if (key == "usbphrases") phrases = val == "1";
        if (key == "usbplayed") played = val == "1";
        if (key == "usbplayed_keep") remember = val == "1";
    }
    config.close();
    std::ofstream settings(data / L"config.txt");
    settings << "usbphrases=" << phrases << "\nusbplayed=" << played << "\nusbplayed_keep=" << remember << "\n";
    settings.close();
    if (!settings) { fs::remove_all(data, ec); fail(L"Cannot write session config."); }
    auto saved = here / L"usbplayed.txt";
    auto session = data / L"usbplayed.txt";
    if (played && remember && fs::exists(saved, ec)) {
        fs::copy_file(saved, session, ec);
        if (ec) { fs::remove_all(data, ec); fail(L"Cannot load played history."); }
    }
    std::wstring cmd''')
s = replace(s, '            fs::remove_all(data, ec);', r'''            if (played && remember && fs::exists(session, ec)) {
                auto pending = here / (std::wstring(L"usbplayed-") + token + L".tmp");
                fs::copy_file(session, pending, ec);
                if (ec || !MoveFileExW(pending.c_str(), saved.c_str(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH))
                    fail(L"Cannot save played history; session data retained.");
            }
            fs::remove_all(data, ec);''')
s = s.replace('L"platendoos", MB_ICONERROR', 'L"USB-Phrases", MB_ICONERROR')
p.write_text(s)
p = root / "core/plat_win.cpp"
s = p.read_text()
a = s.index("std::string configDir()")
b = s.index("std::string resourcesDir()", a)
s = s[:a] + r'''std::string configDir() {
    wchar_t buf[32768];
    DWORD n = GetEnvironmentVariableW(L"USB_PHRASES_SESSION_DIR", buf, 32768);
    if (n && n < 32768) return ensureDir(utf8(std::filesystem::path(std::wstring(buf, n))));
    return ensureDir(knownFolder(FOLDERID_RoamingAppData) + "/usbphrases-lite");
}
std::string logFile() { return configDir() + "/usbphrases-lite.log"; }
std::string cacheDir() { return ensureDir(configDir() + "/cache"); }
''' + s[b:]
p.write_text(s)
p = root / "tools/win/build.sh"
s = p.read_text()
s = replace(s, '$obj/launcher.obj $obj/icon.res $libpaths kernel32.lib shell32.lib user32.lib', '$obj/launcher.obj $obj/icon.res $libpaths kernel32.lib shell32.lib user32.lib ole32.lib')
s = replace(s, '$obj/launcher.obj $obj/icon.res $libpaths', '$obj/launcher.obj $obj/launcher-icon.res $libpaths')
s = replace(s, '$llvm/clang-cl $cflags /c /Fo$obj/launcher.obj -- $here/launcher.cpp', '''cp "$root/../USB-Phrases.ico" "$obj/launcher.ico"
print -r -- '1 ICON "launcher.ico"' > $obj/launcher-icon.rc
( cd $obj && $llvm/llvm-rc -no-preprocess -fo launcher-icon.res launcher-icon.rc )
$llvm/clang-cl $cflags /c /Fo$obj/launcher.obj -- $here/launcher.cpp''')
p.write_text(s)
p = root / "mods/badge_chip.h"
s = p.read_text()
s = replace(s, 'fill ?: [NSColor colorWithSRGBRed:0.16 green:0.47 blue:0.92 alpha:1]', 'fill ?: [NSColor whiteColor]')
s = replace(s, '[[NSColor whiteColor] set];', '[[NSColor colorWithSRGBRed:0.16 green:0.47 blue:0.92 alpha:1] set];')
p.write_text(s)
