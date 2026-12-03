"""Exercise the local map on the shipped Windows sample through private-window key and mouse messages."""
import argparse
import ctypes
from ctypes import wintypes
import hashlib
import json
import math
import os
from pathlib import Path
import re
import subprocess
import time

from quiet_windows import enter_test_desktop, verify_window

user = ctypes.WinDLL("user32", use_last_error=True)
kernel = ctypes.WinDLL("kernel32", use_last_error=True)
enum_callback = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
user.EnumWindows.argtypes = [enum_callback, wintypes.LPARAM]
user.PostMessageW.argtypes = [wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM]
user.GetClientRect.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.RECT)]
kernel.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
kernel.OpenProcess.restype = wintypes.HANDLE
kernel.QueryFullProcessImageNameW.argtypes = [wintypes.HANDLE, wintypes.DWORD, wintypes.LPWSTR, ctypes.POINTER(wintypes.DWORD)]
kernel.CloseHandle.argtypes = [wintypes.HANDLE]
kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
user.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))

def wait_for(read, description, seconds=16):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        result = read()
        if result:
            return result
        time.sleep(.06)
    raise RuntimeError(description)

def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def find_game(exe):
    result = []
    @enum_callback
    def visit(hwnd, _):
        pid = wintypes.DWORD()
        user.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
        title = ctypes.create_unicode_buffer(256)
        user.GetWindowTextW(hwnd, title, len(title))
        if not user.IsWindowVisible(hwnd) or "望归" not in title.value:
            return True
        handle = kernel.OpenProcess(0x101000, False, pid.value)
        if not handle:
            return True
        path = ctypes.create_unicode_buffer(32768)
        count = wintypes.DWORD(len(path))
        if kernel.QueryFullProcessImageNameW(handle, 0, path, ctypes.byref(count)) and Path(path.value) == exe:
            result.append((hwnd, pid.value, handle))
            return False
        kernel.CloseHandle(handle)
        return True
    user.EnumWindows(visit, 0)
    return result[0] if result else None

def post(hwnd, message, param, value):
    if not user.PostMessageW(hwnd, message, param, value):
        raise ctypes.WinError(ctypes.get_last_error())

def key_state(hwnd, vk, down):
    scan = user.MapVirtualKeyW(vk, 0)
    if 0x25 <= vk <= 0x28:
        scan |= 0x100
    flags = 0 if down else 0xc0000000
    post(hwnd, 0x100 if down else 0x101, vk, 1 | (scan << 16) | flags)

def tap(hwnd, vk, hold_seconds=.08):
    key_state(hwnd, vk, True)
    time.sleep(hold_seconds)
    key_state(hwnd, vk, False)
    time.sleep(.15)

def board_position(world):
    # The paper covers the same fixed street bounds as the game. Values are an
    # independent screen oracle, so a wrong input transform changes the saved point.
    factor = min(380 / 1508, 138 / 547)
    return 517 + 212 + (world[0] - 764) * factor, 14 + 108 + (world[1] - 613.5) * factor

def client_point(logical, size):
    scale = min(size[0] / 960, size[1] / 540)
    return tuple(round((extent - view*scale)/2 + coord*scale) for coord, extent, view in zip(logical, size, (960, 540)))

def left_click(hwnd, logical, size):
    point = client_point(logical, size)
    packed = point[0] | (point[1] << 16)
    post(hwnd, 0x200, 0, packed)
    post(hwnd, 0x201, 1, packed)
    time.sleep(.07)
    post(hwnd, 0x202, 0, packed)
    time.sleep(.18)
    return point

def read_slot(path):
    try:
        return path.read_text(encoding="utf8")
    except (FileNotFoundError, PermissionError):
        return ""

def vector(text, field):
    match = re.search(r'"' + field + r'":\s*Vector2\(([-\d.e+]+),\s*([-\d.e+]+)\)', text)
    return tuple(map(float, match.groups())) if match else None

def mark(path):
    text = read_slot(path)
    match = re.search(r'"map_mark":\s*\{(.*?)\}', text, re.S)
    if not match or '"from_map": true' not in match[1] or '"room": "street"' not in match[1]:
        return None
    return vector(match[1], 'p')

def target_active(path):
    return '"guide_target": "my_mark"' in read_slot(path)

def exercise(launcher, output):
    desktop = enter_test_desktop()
    output.mkdir(parents=True, exist_ok=False)
    regular = output/'regular/WangGui_ADV_Short_v3/short_v3.cfg'
    regular.parent.mkdir(parents=True)
    sample = launcher.parent/'samples/ferry.cfg'
    regular.write_bytes(sample.read_bytes())
    local = output/'local'
    local.mkdir()
    env = {**os.environ,'APPDATA':str(regular.parents[1]),'LOCALAPPDATA':str(local)}
    slot = local/'WangGui_Waypoint_Sample/WangGui_ADV_Short_v3/short_v3.cfg'
    exe = launcher.parent/'WangGui_ADV.exe'
    positions, launches, observations = {}, [], []
    def observe(run, label):
        current=read_slot(slot)
        entry={'run':run,'step':label,'map_visible':'"show_minimap": true' in current,'guide_active':target_active(slot),'mark':mark(slot),'foot':vector(current,'pos')}
        observations.append(entry)
        (output/'input-history.json').write_text(json.dumps(observations,indent=2),encoding='utf8')
        return entry

    first_waypoint = None
    for run, size in enumerate([(1600,900),(1024,768)],1):
        log = output/f'game-{run}.log'
        args = [os.environ['COMSPEC'],'/d','/c','call',launcher.name,'--single-window','--audio-driver','Dummy',
                '--position','96,96','--resolution',f'{size[0]}x{size[1]}','--log-file',str(log)]
        subprocess.run(args,cwd=launcher.parent,env=env,check=True,creationflags=subprocess.CREATE_NO_WINDOW,timeout=12)
        hwnd,pid,handle=wait_for(lambda:find_game(exe),'the released sample launcher did not open its expected binary')
        try:
            verify_window(pid)
            rect=wintypes.RECT()
            def sized():
                user.GetClientRect(hwnd,ctypes.byref(rect))
                return (rect.right,rect.bottom)==size
            wait_for(sized,'incorrect game client resolution')
            launches.append({'pid':pid,'client_pixels':list(size),'letterbox_top':client_point((0,0),size)[1]})
            if run==1:
                assert slot.read_bytes()==sample.read_bytes()
            else:
                assert slot.read_bytes()==(output/'before-restart.cfg').read_bytes()
                assert target_active(slot) and math.dist(mark(slot),first_waypoint)<.25
            # The Win32 window exists while Godot is still loading the first scene.
            # Let it finish before the first menu key. A tap itself gets a full write
            # interval so a second M cannot undo a delayed first tap.
            time.sleep(3.2)
            was_visible=observe(run,'title before entering')['map_visible']
            tap(hwnd,13)
            time.sleep(.55)
            expected_map = '"show_minimap": false' if was_visible else '"show_minimap": true'
            for attempt in range(3):
                if attempt:tap(hwnd,13)
                tap(hwnd,ord('M'))
                deadline=time.monotonic()+1.5
                while expected_map not in read_slot(slot) and time.monotonic()<deadline:time.sleep(.06)
                if expected_map in read_slot(slot):break
            assert expected_map in read_slot(slot), 'short M did not toggle the minimap'
            time.sleep(.40)
            assert expected_map in read_slot(slot), 'short M state did not settle'
            observe(run,'short M before holding')
            key_state(hwnd,ord('M'),True)
            try:
                time.sleep(.70)
                click_world = (395,465) if run==1 else (385,465)
                positions[f'click_client_{run}']=left_click(hwnd,board_position(click_world),size)
                def selected():
                    saved=mark(slot)
                    return saved if saved and target_active(slot) and math.dist(saved,click_world)<5 else None
                selected_point=wait_for(selected,'real ground click did not set the street destination')
                positions[f'click_world_{run}']=selected_point
                observe(run,'first ground click')
                water=(743,657)
                left_click(hwnd,board_position(water),size)
                time.sleep(.55)
                assert target_active(slot) and math.dist(mark(slot),selected_point)<.25
                observe(run,'water rejected')
                if run==1:
                    first_waypoint=selected_point
                else:
                    tap(hwnd,9)
                    for key in [ord('D'),0x27]:
                        tap(hwnd,key,.017)
                    tap(hwnd,ord('E'))
                    def keyboard_mark():
                        saved=mark(slot)
                        return saved if saved and target_active(slot) and 332<saved[0]<380 and abs(saved[1]-465)<5 else None
                    positions['keyboard_world']=wait_for(keyboard_mark,'keyboard pencil did not place a new goal')
                    assert math.dist(vector(read_slot(slot),'pos'),(317,465))<4
            finally:
                key_state(hwnd,ord('M'),False)
            time.sleep(.35)
            observe(run,'after long M released')
            assert expected_map in read_slot(slot)
            if run==2:
                key_state(hwnd,ord('D'),True)
                try:
                    wait_for(lambda:'"guide_target": ""' in read_slot(slot),'walking to the marked footpoint did not finish guidance',4)
                finally:key_state(hwnd,ord('D'),False)
                arrived_at=vector(read_slot(slot),'pos')
                assert math.dist(arrived_at,positions['keyboard_world'])<17
                positions['arrived_at']=arrived_at
        finally:
            try:
                post(hwnd,0x10,0,0)
                if kernel.WaitForSingleObject(handle,15000)!=0:
                    raise RuntimeError('the sample game did not close')
            finally:kernel.CloseHandle(handle)
        if run==1:(output/'before-restart.cfg').write_bytes(slot.read_bytes())
    assert regular.read_bytes()==sample.read_bytes() and launches[1]['letterbox_top']>0
    info={'passed':True,'desktop':desktop,'private_window_verified':True,'launches':launches,'coordinates':positions,
          'valid_ground':True,'invalid_ground_preserved_previous_mark':True,'resumed_same_mark':True,'keyboard_aim':True,
          'walk_arrival':True,'regular_slot_unchanged':True,'driver_sha256':sha(Path(__file__)), 'sample_sha256':sha(sample),'launcher_sha256':sha(launcher),
          'release_exe_sha256':sha(exe),'release_pck_sha256':sha(exe.with_suffix('.pck'))}
    (output/'report.json').write_text(json.dumps(info,ensure_ascii=False,indent=2),encoding='utf8')
    print(json.dumps(info,ensure_ascii=False))

if __name__ == '__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('launcher',type=Path)
    cli.add_argument('empty_profile',type=Path)
    args=cli.parse_args()
    exercise(args.launcher.resolve(),args.empty_profile.resolve())
