"""Exercise the packaged mill lamp sample through its Windows launcher and real key events."""
import ctypes
from ctypes import wintypes as win
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

from quiet_windows import enter_test_desktop, verify_window


desktop = enter_test_desktop()
launcher = Path(sys.argv[1]).resolve()
profile = Path(sys.argv[2]).resolve()
profile.mkdir(parents=True, exist_ok=False)
sample = launcher.parent / "samples" / "mill_fit.cfg"
binary = launcher.parent / "WangGui_ADV.exe"
regular_slot = profile / "regular/WangGui_ADV_Short_v3/short_v3.cfg"
regular_slot.parent.mkdir(parents=True)
regular_slot.write_bytes(sample.read_bytes())
local = profile / "local"
local.mkdir()
env = dict(os.environ, APPDATA=str(regular_slot.parents[1]), LOCALAPPDATA=str(local))
slot = local / "WangGui_MillFit_Sample/WangGui_ADV_Short_v3/short_v3.cfg"
user = ctypes.WinDLL("user32", use_last_error=True)
kernel = ctypes.WinDLL("kernel32", use_last_error=True)
callback_type = ctypes.WINFUNCTYPE(win.BOOL, win.HWND, win.LPARAM)
kernel.OpenProcess.argtypes = [win.DWORD, win.BOOL, win.DWORD]
kernel.OpenProcess.restype = win.HANDLE
kernel.CloseHandle.argtypes = [win.HANDLE]
kernel.QueryFullProcessImageNameW.argtypes = [win.HANDLE, win.DWORD, win.LPWSTR, ctypes.POINTER(win.DWORD)]
kernel.WaitForSingleObject.argtypes = [win.HANDLE, win.DWORD]
user.EnumWindows.argtypes = [callback_type, win.LPARAM]
user.PostMessageW.argtypes = [win.HWND, win.UINT, win.WPARAM, win.LPARAM]
history = []


def until(read, label):
    deadline = time.monotonic() + 15
    while time.monotonic() < deadline:
        value = read()
        if value:
            return value
        time.sleep(.08)
    raise RuntimeError(label)


def open_sample(log_name):
    command = [os.environ["COMSPEC"], "/d", "/c", "call", launcher.name,
               "--single-window", "--audio-driver", "Dummy", "--log-file", str(profile / log_name)]
    subprocess.run(command, cwd=launcher.parent, env=env, check=True,
                   creationflags=subprocess.CREATE_NO_WINDOW, timeout=15)

    def find_game():
        found = []
        @callback_type
        def visit(hwnd, _):
            title = ctypes.create_unicode_buffer(256)
            user.GetWindowTextW(hwnd, title, len(title))
            if "木托上的灯" not in title.value:
                return True
            pid = win.DWORD()
            user.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
            handle = kernel.OpenProcess(0x101000, False, pid.value)
            if not handle:
                return True
            buf = ctypes.create_unicode_buffer(32768)
            length = win.DWORD(len(buf))
            if kernel.QueryFullProcessImageNameW(handle, 0, buf, ctypes.byref(length)) and Path(buf.value) == binary:
                found.append((hwnd, pid.value, handle))
                return False
            kernel.CloseHandle(handle)
            return True
        user.EnumWindows(visit, 0)
        return found[0] if found else None

    hwnd, pid, handle = until(find_game, "launcher did not open the shipped executable")
    verify_window(pid)
    time.sleep(1.15)
    return hwnd, pid, handle


def key(hwnd, vk, seconds=.07):
    scan = user.MapVirtualKeyW(vk, 0)
    for msg, flags in [(0x100, 0), (0x101, 0xC0000000)]:
        if not user.PostMessageW(hwnd, msg, vk, 1 | (scan << 16) | flags):
            raise ctypes.WinError(ctypes.get_last_error())
        time.sleep(seconds if msg == 0x100 else .17)
    history.append([vk, round(seconds * 1000)])


def text_slot():
    try:
        return slot.read_text(encoding="utf-8")
    except FileNotFoundError:
        return ""


def foot():
    m = re.search(r'"pos": Vector2\(([-.0-9]+), ([-.0-9]+)\)', text_slot())
    return tuple(map(float, m.groups())) if m else None


def close_game(hwnd, handle):
    try:
        user.PostMessageW(hwnd, 0x10, 0, 0)
        if kernel.WaitForSingleObject(handle, 12000) != 0:
            raise RuntimeError("packaged game did not close")
    finally:
        kernel.CloseHandle(handle)


hwnd, pid1, handle = open_sample("first.log")
try:
    assert slot.read_bytes() == sample.read_bytes()
    start = foot()
    # A visible top-level window can precede Godot's first interactive frame.
    # Enter is harmless during walking. M only persists on its release in walk mode.
    # Wait for positive evidence from this launch before sending the menu sequence.
    def enter_and_fold_map():
        if '"show_minimap": false' in text_slot():
            return True
        key(hwnd, 13)
        key(hwnd, ord("M"))
        time.sleep(.35)
        return '"show_minimap": false' in text_slot()

    until(enter_and_fold_map, "sample never accepted input in walking mode")
    key(hwnd, ord("M"))
    until(lambda: '"show_minimap": true' in text_slot(), "restore map before examining the door")
    key(hwnd, ord("E")); key(hwnd, 13)
    until(lambda: '"iron_examined": true' in text_slot(), "default option did not inspect the iron hook")
    key(hwnd, 27)
    key(hwnd, ord("E")); key(hwnd, ord("S")); key(hwnd, 13)
    key(hwnd, ord("R"))
    until(lambda: '"mill_fit_rope": true' in text_slot(), "second hook option did not enter the fitting")
    key(hwnd, ord("D")); key(hwnd, ord("E")); key(hwnd, ord("R"))
    assert '"lamp_imprint"' not in text_slot()
    key(hwnd, ord("E")); key(hwnd, ord("A")); key(hwnd, ord("E"))
    until(lambda: '"lamp_imprint"' in text_slot(), "wooden foot did not match the low groove")
    key(hwnd, ord("E")); key(hwnd, ord("R"))
    until(lambda: '"mill_fit_rope": true' in text_slot(), "rope comparison did not reach the save")
    assert '"mill_fit_lit": true' in text_slot()
    key(hwnd, 27)
    key(hwnd, ord("D"), .20); key(hwnd, 27)
    moved = until(lambda: (p := foot()) and p != start and p, "WASD after putting away the lamp")
finally:
    close_game(hwnd, handle)
after_walk = slot.read_bytes()
hwnd, pid2, handle = open_sample("second.log")
try:
    assert after_walk == slot.read_bytes()
    until(enter_and_fold_map, "resumed character did not respond to M")
    assert foot() == moved and '"mill_fit_rope": true' in text_slot() and '"lamp_imprint"' in text_slot()
finally:
    close_game(hwnd, handle)
assert regular_slot.read_bytes() == sample.read_bytes()
report = dict(passed=True, desktop=desktop, first_pid=pid1, resumed_pid=pid2, input=history,
              starting_point=start, resumed_point=moved, rope_matched=True, regular_slot_untouched=True,
              fixture_sha256=hashlib.sha256(sample.read_bytes()).hexdigest())
(profile / "result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(report, ensure_ascii=False))
