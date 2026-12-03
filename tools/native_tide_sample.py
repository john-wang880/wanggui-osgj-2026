"""Use the delivered sample launcher and real Windows input to make and replace tide-gauge rubbings."""
import argparse
import ctypes
from ctypes import wintypes
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

from native_waypoint import (client_point, find_game, kernel, left_click, post, read_slot,
                             sha, tap, user, wait_for)
from quiet_windows import enter_test_desktop, verify_window

def stored_rubbing(slot):
    match=re.search(r'"tide_print":\s*\{([^{}]*)\}',read_slot(slot))
    if not match:return None
    pairs=dict(re.findall(r'"(slot|mask)":\s*(\d+)',match[1]))
    return {key:int(value) for key,value in pairs.items()}

def chart_mark(slot):
    match=re.search(r'"map_mark":\s*\{([^{}]*)\}',read_slot(slot))
    return match[1].strip() if match else ''

def near_gauge(slot):
    return '"room": "market"' in read_slot(slot)

def open_rubbing(hwnd):
    for code in [ord('E'),ord('S'),ord('E')]:
        tap(hwnd,code)

def drag_rubbing(hwnd,size):
    path=[(131+280*i/18,190) for i in range(19)]
    pixels=[client_point(point,size) for point in path]
    packed=[x|(y<<16) for x,y in pixels]
    post(hwnd,0x200,0,packed[0])
    post(hwnd,0x201,1,packed[0])
    for xy in packed[1:]:
        post(hwnd,0x200,1,xy)
        time.sleep(.043)
    post(hwnd,0x202,0,packed[-1]);time.sleep(.23)
    return [pixels[0],pixels[-1]]

def wait_rubbing(slot,size,mask):
    goal={'slot':size,'mask':mask}
    wait_for(lambda:stored_rubbing(slot)==goal,'tide_print not saved as '+str(goal))
    notes=re.search(r'"notes":\s*\[([^\]]*)\]',read_slot(slot))
    assert notes and '"tide_print"' in notes[1]
    return goal

def launch(launcher,env,size,log,expected_slot):
    command=[os.environ['COMSPEC'],'/d','/c','call',launcher.name,'--single-window','--audio-driver','Dummy',
             '--position','96,96','--resolution',f'{size[0]}x{size[1]}','--log-file',str(log)]
    subprocess.run(command,cwd=launcher.parent,env=env,check=True,creationflags=subprocess.CREATE_NO_WINDOW,timeout=15)
    hwnd,pid,handle=wait_for(lambda:find_game(launcher.parent/'WangGui_ADV.exe'),'real sample executable missing')
    try:
        verify_window(pid)
        rc=wintypes.RECT()
        def correctly_sized():
            user.GetClientRect(hwnd,ctypes.byref(rc))
            return (rc.right,rc.bottom)==size
        wait_for(correctly_sized,'unexpected client size')
        wait_for(lambda:expected_slot.is_file(),'sample launcher did not create profile')
        time.sleep(3.2)
    except BaseException:
        if hwnd:post(hwnd,0x10,0,0)
        kernel.CloseHandle(handle)
        raise
    return hwnd,pid,handle

def exercise(launcher,out):
    desktop=enter_test_desktop()
    out.mkdir(parents=True,exist_ok=False)
    command=launcher.read_bytes().decode('utf8',errors='replace')
    sample_name=re.search(r'%~dp0samples\\([^"]+\.cfg)',command,re.I)[1]
    private_id=re.search(r'APPDATA=%LOCALAPPDATA%\\([^"]+)',command,re.I)[1]
    sample=launcher.parent/'samples'/sample_name
    regular=out/'regular/WangGui_ADV_Short_v3/short_v3.cfg'
    regular.parent.mkdir(parents=True);regular.write_bytes(sample.read_bytes())
    local=out/'local';local.mkdir()
    env={**os.environ,'APPDATA':str(regular.parents[1]),'LOCALAPPDATA':str(local)}
    slot=local/private_id/'WangGui_ADV_Short_v3/short_v3.cfg'
    preserved=None
    info={'private_desktop':desktop,'samples':{},'launches':[]}
    for turn,size in enumerate([(1600,900),(1024,768)],1):
        hwnd,pid,handle=launch(launcher,env,size,out/f'game-{turn}.log',slot)
        try:
            assert near_gauge(slot)
            if turn==1:
                assert slot.read_bytes()==sample.read_bytes() and stored_rubbing(slot) is None
            else:
                assert slot.read_bytes()==(out/'after-restart-source.cfg').read_bytes()
                assert stored_rubbing(slot)=={'slot':2,'mask':12} and chart_mark(slot)==preserved
            info['launches'].append({'pid':pid,'client':size,'letterbox_top':client_point((0,0),size)[1]})
            tap(hwnd,13);time.sleep(.45)
            if turn==1:
                # Keep an actual spatial mark throughout both sessions.
                if not chart_mark(slot):
                    tap(hwnd,ord('G'));tap(hwnd,ord('F'));tap(hwnd,ord('G'))
                    wait_for(lambda:bool(chart_mark(slot)),'could not make the independent chart mark')
                preserved=chart_mark(slot)
                for name,level,arrow,mask in [('high',0,'D',24),('low',2,'A',12)]:
                    before=stored_rubbing(slot)
                    open_rubbing(hwnd)
                    for _ in range(level):tap(hwnd,ord('S'))
                    tap(hwnd,ord('E'));tap(hwnd,ord(arrow),.06)
                    tap(hwnd,ord('E'))
                    assert stored_rubbing(slot)==before
                    tap(hwnd,ord('E'))
                    info['samples'][name]=wait_rubbing(slot,level,mask)
                    assert chart_mark(slot)==preserved
                    shutil.copyfile(slot,out/(name+'.cfg'))
            else:
                # The same result must survive an abandoned replacement.
                open_rubbing(hwnd)
                left_click(hwnd,(272,187),size);left_click(hwnd,(799,416),size)
                drag_rubbing(hwnd,size);left_click(hwnd,(799,416),size)
                assert stored_rubbing(slot)=={'slot':2,'mask':12}
                left_click(hwnd,(799,460),size)
                left_click(hwnd,(799,460),size)
                assert stored_rubbing(slot)=={'slot':2,'mask':12}
                open_rubbing(hwnd)
                left_click(hwnd,(272,187),size);left_click(hwnd,(799,416),size)
                info['drag_client']=drag_rubbing(hwnd,size)
                left_click(hwnd,(799,416),size);left_click(hwnd,(799,416),size)
                info['samples']['middle']=wait_rubbing(slot,1,255)
                assert chart_mark(slot)==preserved
                shutil.copyfile(slot,out/'middle.cfg')
        finally:
            try:
                post(hwnd,0x10,0,0)
                if kernel.WaitForSingleObject(handle,15000)!=0:raise RuntimeError('game did not close')
            finally:kernel.CloseHandle(handle)
        if turn==1:shutil.copyfile(slot,out/'after-restart-source.cfg')
    assert info['launches'][1]['letterbox_top']==96 and regular.read_bytes()==sample.read_bytes()
    info.update(passed=True,retained_chart_mark=preserved,regular_slot_unchanged=True,replacement_after_relaunch=True,
                no_commit_until_kept=True,private_window_verified=True,exe_sha256=sha(launcher.parent/'WangGui_ADV.exe'),
                pck_sha256=sha(launcher.parent/'WangGui_ADV.pck'),sample_sha256=sha(sample),driver_sha256=sha(Path(__file__)))
    (out/'report.json').write_text(json.dumps(info,ensure_ascii=False,indent=2),encoding='utf8')
    print(json.dumps(info,ensure_ascii=False))

if __name__=='__main__':
    arguments=argparse.ArgumentParser(description=__doc__)
    arguments.add_argument('launcher',type=Path)
    arguments.add_argument('fresh_profile',type=Path)
    a=arguments.parse_args()
    exercise(a.launcher.resolve(),a.fresh_profile.resolve())
