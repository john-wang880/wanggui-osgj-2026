"""Check keyboard input in the release window on a private Windows desktop.

Run the ferry walk from a new slot with: native_smoke.py EXE EMPTY_PROFILE ferry_walk
"""
import ctypes
from ctypes import wintypes
from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import sys
import time

from quiet_windows import enter_test_desktop, verify_window

private_desktop=enter_test_desktop()
exe=Path(sys.argv[1]).resolve()
folder=Path(sys.argv[2]).resolve()
folder.mkdir(parents=True,exist_ok=True)
env=dict(os.environ,APPDATA=str(folder/'roaming'),LOCALAPPDATA=str(folder/'local'))
for name in ('APPDATA','LOCALAPPDATA'):Path(env[name]).mkdir(exist_ok=True)
ferry_walk = sys.argv[3:] == ['ferry_walk']
fixture = Path(sys.argv[3]).resolve() if len(sys.argv)>3 and not ferry_walk else None
slot=folder/'roaming/WangGui_ADV_Short_v3/short_v3.cfg'
if ferry_walk and (slot.exists() or slot.with_suffix('.cfg.bak').exists()):
    raise SystemExit('The ferry walk starts in a fresh test profile.')
if fixture:
    slot.parent.mkdir(parents=True,exist_ok=True)
    if slot.exists():
        raise SystemExit('Choose an empty test profile')
    shutil.copyfile(fixture,slot)
user32=ctypes.windll.user32
pointer_test=bool(sys.argv[4:] and sys.argv[4] in ('chart_wide','chart_tall','talk_wide','talk_tall','supper_wide','supper_tall'))
if pointer_test:user32.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))
callback=ctypes.WINFUNCTYPE(wintypes.BOOL,wintypes.HWND,wintypes.LPARAM)
# Keep the boarding cinematic on a real monitor so Windows delivers its input frame by frame.
on_screen=pointer_test or ferry_walk or (fixture is not None and not sys.argv[4:])
startup=subprocess.STARTUPINFO()
startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW
startup.wShowWindow=4
def launch_game():
    args=[str(exe),'--single-window','--position','104,104' if on_screen else '24000,24000','--audio-driver','Dummy']
    return subprocess.Popen(args,cwd=exe.parent,env=env,startupinfo=startup)

proc=launch_game()
ferry_keys=[]
def window():
    found=[]
    @callback
    def visit(hwnd,unused):
        pid=wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd,ctypes.byref(pid))
        name=ctypes.create_unicode_buffer(120)
        user32.GetWindowTextW(hwnd,name,len(name))
        if pid.value==proc.pid and '木托上的灯' in name.value:found.append(hwnd)
        return True
    user32.EnumWindows(visit,0)
    return found[0] if found else 0
def until(fn,label):
    for _ in range(100):
        result=fn()
        if result:return result
        if proc.poll() is not None:break
        time.sleep(.08)
    raise AssertionError(label)
def key(v,seconds=.05):
    scan=user32.MapVirtualKeyW(v,0)
    if 0x25<=v<=0x28:scan|=0x100  # Cursor cluster sends extended scan codes.
    user32.PostMessageW(hwnd,0x100,v,1|(scan<<16))
    time.sleep(seconds)
    user32.PostMessageW(hwnd,0x101,v,1|(scan<<16)|0xc0000000)
    if ferry_walk:
        label={13:'Enter',27:'Esc'}.get(v,chr(v))
        ferry_keys.append({'key':label,'held_ms':round(seconds*1000)})
    time.sleep(.16)
def save():
    try:
        return slot.read_text(encoding='utf-8')
    except FileNotFoundError:
        return ''
def position():
    m=re.search(r'"pos": Vector2\(([-.0-9]+), ([-.0-9]+)\)',save())
    return tuple(map(float,m.groups())) if m else ()

def run_ferry_walk():
    global hwnd,proc

    def save_copy(name):
        dst=folder/(name+'.cfg')
        shutil.copyfile(slot,dst)
        return dst.name

    def walk_axis(axis,target):
        # Pausing saves the actual foot. Correct the next physical keypress
        # from that coordinate when Windows delivers the hold a few ticks late.
        for _ in range(6):
            before=position()
            delta=target-before[axis]
            if abs(delta)<=8:
                return before
            negative,positive=('A','D') if axis==0 else ('W','S')
            key(ord(positive if delta>0 else negative),min(.74,abs(delta)/198))
            key(27)
            until(lambda:(at:=position()) and at!=before,'walk towards the ferry landmark from '+str(before))
            key(27)
        raise AssertionError(('Could not reach ferry waypoint',position(),axis,target))

    def leave_game():
        key(27)
        for _ in range(3):key(ord('S'))
        key(13)
        key(ord('S'));key(ord('S'));key(13)
        assert proc.wait(timeout=8)==0

    at_home=until(position,'starting in the new home')
    assert '"room": "home"' in save()
    walk_axis(1,936)
    key(ord('E'))
    until(lambda:'"room": "street"' in save(),'walked out the front door')
    street=position()
    assert '"ferry_board_up": true' not in save() and '"ferry_answer": true' not in save()
    assert '"show_minimap": true' in save()
    key(ord('M'))
    until(lambda:'"show_minimap": false' in save(),'short M folded the map and saved its preference')
    folded=save_copy('00a-map-folded')
    key(ord('M'))
    until(lambda:'"show_minimap": true' in save(),'second short M reopened the map')
    reopened=save_copy('00b-map-reopened')
    key(ord('M'),.65)
    board=walk_axis(0,510)
    key(ord('E'))
    until(lambda:'"ferry_board_up": true' in save(),'raised the ferry board')
    assert '"ferry_answer": true' not in save()
    # Raising the board wrote a new snapshot after M was released.
    assert '"show_minimap": true' in save(),'holding M changed the saved map preference'
    raised=save_copy('01-ferry-board-raised')

    key(ord('S'),.47)
    until(lambda:'"ferry_answer": true' in save(),'heard the reply on approach')
    assert '"ferry_board_up": true' in save()
    answered=save_copy('02-ferry-answer')
    at_answer=position()
    assert at_answer[1]>board[1]+24,(at_answer,board)

    leave_game()
    first_pid=proc.pid
    proc=launch_game()
    hwnd=until(window,'window after restarting')
    verify_window(proc.pid)
    time.sleep(1)
    key(13)
    assert '"ferry_answer": true' in save() and '"show_minimap": true' in save()
    walk_axis(1,465)
    key(ord('E'))
    until(lambda:(data:=save()) and '"ferry_board_up": true' not in data and '"ferry_answer": true' in data,
          'lowered the same board after continuing from disk')
    lowered=save_copy('03-ferry-board-lowered')
    leave_game()
    return {'passed':True,'from_new_game':True,'home':at_home,'street':street,'board':board,
            'heard_at':at_answer,'first_pid':first_pid,'resumed_pid':proc.pid,
            'checkpoints':[folded,reopened,raised,answered,lowered],
            'long_m_preserved_open_map':True,'window_keys':ferry_keys}
def run_chapter():
    time.sleep(.8)
    key(ord('E'));time.sleep(.35);key(ord('E'))
    backup=folder/'roaming/WangGui_ADV_Short_v3/short_v3.cfg.bak'
    def embarked():
        if '"boarding": true' in save():return 'crossing'
        if '"rescued": true' in save() and backup.exists() and '"boarding": true' in backup.read_text(encoding='utf8'):return 'landed'
        return ''
    if until(embarked,'selected boarding with actual native keys')=='crossing':key(27)
    else:time.sleep(4.0)  # Let the optional docking animation reach the boatwoman's line.
    until(lambda:'"rescued": true' in save() and '"room": "street"' in save(),'three passengers landed')
    key(ord('E'))
    key(ord('W'),.14);key(ord('A'),.16)
    key(ord('E'));key(ord('S'));key(ord('E'))
    until(lambda:'"father_home": true' in save() and '"room": "home"' in save(),'father reached home')
    key(ord('E'));key(ord('W'),.50)
    key(ord('E'));key(ord('E'))
    until(lambda:'"supper": true' in save(),'supper ending saved')
    key(ord('S'));key(13)
    key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'native_boarding':True,'landed':True,'father_home':True,'supper':True,'menu_exit':True}

def follower():
    match=re.search(r'"foot": Vector2\(([-.0-9]+), ([-.0-9]+)\)',save())
    return tuple(map(float,match.groups())) if match else ()

def run_mark():
    start=until(position,'wharf save')
    key(ord('G'));key(ord('F'));key(27)
    until(lambda:'"map_mark": {' in save() and '"near":' in save(),'marked physical world coordinate')
    key(ord('A'),.45)
    key(ord('G'));key(ord('W'));key(ord('W'));key(13)
    until(lambda:'"guide_target": "my_mark"' in save(),'chosen custom mark on map')
    assert position()[0]<start[0]-20,(start,position())
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(13)
    until(lambda:'"guide_target": "my_mark"' in save() and '"room": "street"' in save(),'restored target')
    key(ord('G'));key(ord('X'));key(27)
    until(lambda:'"guide_target": ""' in save() and '"map_mark": {}' in save(),'erased an active mark')
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'placed':True,'walked':True,'revisited':True,'erased':True}

def run_gallery():
    start=until(position,'gallery checkpoint')
    key(ord('E'))
    until(lambda:'"measure_parked": true' in save(),'native roll into bay')
    parked=position()
    assert parked[0]<start[0]-110 and parked[1]>start[1]+135,(start,parked)
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(13)
    assert position()==parked
    key(ord('E'))
    until(lambda:'"measure_parked": false' in save(),'native return roll across aisle')
    restored=position()
    assert abs(restored[0]-start[0])<1 and abs(restored[1]-start[1])<18,(restored,start)
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'start':start,'parked':parked,'restored':restored,'resume_exact':True}

def run_net_shed(table=False):
    if table:
        key(ord('E'));key(ord('E'))
        assert '"shed_patch"' not in save()
        key(ord('D'));key(ord('R'));key(ord('E'))
        until(lambda:'"shed_patch"' in save(),'felt the red repair in the workbench')
        key(27)
    else:
        key(ord('E'))
        until(lambda:'"shed_net_up": true' in save(),'gather wet net')
        key(ord('D'),.74)
        key(27)
        until(lambda:position() and position()[0]>825,'walk across the previously blocked boardwalk')
        key(27)
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(13)
    until(lambda:'"room": "shed"' in save(),'resume inside the net shed')
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'resumed_in_shed':True,'interaction':'read_red_repair' if table else 'opened_and_crossed_wet_deck'}

def run_sketch():
    key(ord('E'));key(ord('E'))
    key(13);key(ord('R'));key(ord('R'))
    key(ord('E'));key(ord('D'));key(ord('D'));key(ord('E'));key(13)
    until(lambda:'"sketch_sorted": true' in save(),'ordered the three physical sheets')
    key(ord('D'));key(ord('E'));key(27)
    until(lambda:'"sketch_ready": true' in save() and '"sketch_style": 1' in save(),'chose the street-view drawing')
    key(ord('A'),.36);key(ord('W'),.20);key(ord('E'));key(ord('E'))
    until(lambda:'"sketch_site": "board_west"' in save() and '"sketch_west"' in save(),'hung the actual chart at the west display')
    key(27);key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(13)
    until(lambda:'"sketch_site": "board_west"' in save(),'persistent gallery after resume')
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'ordered':True,'style':'street','display':'board_west','menu_exit':True}

def window_pointer(size):
    # Window messages go to this test instance only. Account for letterbox bars.
    rec=wintypes.RECT()
    user32.GetWindowRect(hwnd,ctypes.byref(rec))
    client=wintypes.RECT()
    user32.GetClientRect(hwnd,ctypes.byref(client))
    wanted=(1024,768) if size.endswith('_tall') else (1600,900)
    user32.SetWindowPos(hwnd,0,0,0,wanted[0]+rec.right-rec.left-client.right,wanted[1]+rec.bottom-rec.top-client.bottom,0x16)
    time.sleep(.35)
    user32.GetClientRect(hwnd,ctypes.byref(client))
    w,h=client.right,client.bottom
    assert (w,h)==wanted,(w,h,wanted)
    def click(x,y):
        scale=min(w/960,h/540)
        px=round((w-960*scale)/2+x*scale);py=round((h-540*scale)/2+y*scale)
        coord=px|(py<<16)
        user32.PostMessageW(hwnd,0x0200,0,coord)
        user32.PostMessageW(hwnd,0x0201,1,coord);time.sleep(.06)
        user32.PostMessageW(hwnd,0x0202,0,coord);time.sleep(.18)
    return click,w,h

def run_supper(size):
    click,w,h=window_pointer(size)
    click(130,337)
    time.sleep(.5)
    start=position()
    key(ord('E'))
    until(lambda:'"rice_place": "hand"' in save(),'picked up the empty bowl')
    key(ord('D'),1.24)
    key(ord('W'),.90)
    key(ord('E'))
    until(lambda:'"rice_place": "table"' in save(),'walked to the empty seat and set down the bowl')
    assert '"rice_saved"' in save() and position()!=start
    placed=position()
    return_to_title_y=303  # Fourth row of the five-item pause menu, in 960x540 layout units.
    key(27);click(437,return_to_title_y)
    click(130,382);click(385,242);click(130,337)
    time.sleep(.35)
    key(ord('A'),.20);key(27)
    until(lambda:position()[0]<placed[0]-10 and '"rice_saved"' in save(),'kept progress after choosing the existing slot')
    click(437,return_to_title_y);click(133,422)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'client':[w,h],'bench':start,'table':placed,'reloaded_at_table':True}

def run_town_map(size):
    click,w,h=window_pointer(size)
    start=position()
    key(ord('G'));click(500,152);click(756,366)
    until(lambda:'"guide_target": "tea"' in save(),'mouse selected the tea shop from its map symbol')
    key(ord('G'));click(226,285);key(0x27);key(13)
    until(lambda:'"guide_target": "gauge"' in save(),'direction key selected river gauge from market')
    key(ord('G'));click(754,432);click(756,366)
    until(lambda:'"guide_target": ""' in save(),'unpin without moving')
    assert position()==start
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'client':[w,h],'mouse_target':'tea','direction_target':'gauge','unchanged_foot':start}

def run_conversation(size):
    click,w,h=window_pointer(size)
    start=position();key(ord('E'))
    click(166,234)
    until(lambda:'"asked/teaman/askwater": true' in save(),'clicked the second question')
    click(460,115);key(ord('E'));click(168,195)
    until(lambda:'"asked/teaman/asksound": true' in save(),'clicked the reply and asked a different question')
    key(27);key(ord('E'));click(168,348)
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    assert position()==start
    return {'passed':True,'client':[w,h],'questions':['askwater','asksound'],'foot':start,'farewell':True}

def run_court(mode):
    start=position()
    key(0x70)  # F1 opens the controls page without changing the selected object.
    key(ord('W'),.25);key(0x70)
    key(27);time.sleep(.08)
    assert position()==start,(position(),start)
    key(27)
    if mode=='court_cloth':
        key(ord('A'),.40);key(ord('E'))
        until(lambda:'"yard_load": "cloth"' in save(),'lift hanging cloth')
        key(ord('D'),.56);key(ord('W'),.27);key(ord('E'))
        until(lambda:'"court_cloth": 1' in save(),'hang cloth on eastern hook')
        key(ord('A'),1.5);key(27)
        until(lambda:position() and position()[0]<700,'cross back lane');at=position();key(27)
        assert '"court_basket":' not in save()
    elif mode=='court_basket':
        # The starting point follows a real pickup made in the independent gallery route.
        assert '"yard_load": "basket"' in save()
        key(ord('A'),.75);key(ord('S'),.25);key(ord('E'))
        until(lambda:'"court_basket": 0' in save(),'nest baskets on the west side')
        key(ord('D'),1.45);key(27)
        until(lambda:position() and position()[0]>820,'cross front lane');at=position();key(27)
    else:
        assert '"yard_load": "cloth"' in save()
        key(ord('D'),.58);key(ord('W'),.26);key(ord('E'))
        until(lambda:'"court_cloth": 1' in save(),'put away cloth after resuming');at=position()
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'mode':mode,'help_returns_to_foot':start,'finish':at}

def run_hinge(mode):
    e=lambda:key(ord('E'))
    if mode=='hinge_rope':
        key(ord('A'),1.14);key(ord('W'),.72);e()
        until(lambda:'"board_line": true' in save(),'take up the ordinary rope')
        key(ord('D'),.4);key(ord('W'),.77);e()
        until(lambda:'"board_method": "rope"' in save(),'loop rope around upper wall ring')
        key(ord('S'),1.75);key(ord('D'),.55);e()
    elif mode=='hinge_hook':
        e();until(lambda:'"board_method": "hook"' in save(),'bring down the ring with a hook')
        time.sleep(1.1);key(ord('A'),.18);key(ord('S'),.24);e()
    elif mode=='hinge_tea':
        e();until(lambda:'"board_method": "tea"' in save(),'tea keeper holds the cable')
        time.sleep(1.1);key(ord('S'),.38);e()
    else:
        start=position();assert 678<start[0]<883,start
        key(ord('D'),1.4);until(lambda:'"hinge_cross"' in save(),'finished a crossing resumed in mid-channel')
        result={'passed':True,'resumed_on_deck':start}
    if mode!='hinge_resume':
        key(ord('D'));key(ord('D'))
        if mode!='hinge_tea':
            assert '"board_locked": true' not in save()
            key(ord('A'));key(ord('S'));key(ord('D'));key(ord('D'))
        until(lambda:'"board_locked": true' in save() and '"hinge_pin"' in save(),'physically seated the pin through both eyes')
        e();key(ord('W'),.22);key(ord('D'),1.65)
        until(lambda:'"hinge_cross"' in save(),'walked over to the dye bank on the latched board')
        result={'passed':True,'method':mode,'latched':True,'crossed':True,'east_bank':position()}
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return result

def run_channel(mode):
    if mode == 'channel':
        start=position()
        key(ord('E'));key(ord('E'));key(ord('D'));key(ord('R'));key(ord('E'))
        until(lambda:'"float_knot": 1' in save(),'tied two short tails on actual wooden float')
        key(ord('E'))
        until(lambda:'"float_run_knot": 1' in save() and '"drift": "moving"' in save(),'released marked wood')
        key(ord('S'),1.00);key(ord('A'),.26)
        key(27)
        at=until(lambda:position() if position()!=start else (),'walk south along stone caps')
        assert 952<at[0]<1040 and 603<at[1]<697,(start,at)
        key(27);key(ord('E'));key(ord('E'))
        until(lambda:'"float_mouth"' in save(),'watched own knot come out without dialogue')
        key(ord('W'),.65);key(ord('A'),2.45);key(ord('S'),.83)
        key(27);west=position();key(27)
        assert 460<west[0]<555 and 635<west[1]<715,west
        until(lambda:'"float_rest_north": true' in save(),'arrived at the branch catch')
        key(ord('E'))
        until(lambda:'"float_west"' in save(),'retrieved same two-tailed float on the far bank')
        key(27)
        result={'passed':True,'double_tail':True,'intake':start,'stone_mouth':at,'west_steps':west,'saw_mouth_and_recovered':True}
    elif mode=='channel_west':
        assert '"float_mouth"' not in save()
        key(ord('E'));until(lambda:'"float_west"' in save(),'returning after missing the outlet')
        assert '"float_mouth"' not in save()
        key(27);result={'passed':True,'missed_mouth_recovered_later':True}
    else:
        key(ord('E'));key(ord('E'));until(lambda:'"float_out"' in save(),'recover wood from outside wall')
        key(27);key(ord('E'));key(ord('E'));until(lambda:'"wrongwater"' in save(),'separate gutter wood')
        key(27);result={'passed':True,'independent_south_flows':True}
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return result

def run_inner_quay(mode):
    key(ord('R'))
    if mode == 'quay_tag':
        key(ord('R'))
        assert '"quay_sign"' not in save()
        key(ord('E'))
        note = 'quay_sign'
    elif mode == 'quay_window':
        key(ord('R'))
        assert '"quay_window"' not in save()
        key(ord('W')); key(ord('R'))
        note = 'quay_window'
    else:
        key(ord('R'))
        until(lambda: '"quay_seat"' in save(), 'hardware observed from the dock')
        key(ord('E'))
        note = 'quay_compare'
    until(lambda: f'"{note}"' in save(), 'inspected the fixture with native keyboard input')
    if mode == 'quay_compare': assert '"lamp_seat": "bag"' in save()
    key(27); key(27)
    for _ in range(3): key(ord('S'))
    key(13); key(13)
    if mode == 'quay_tag':
        until(lambda: '"quay_tag_reverse": true' in save(), 'reverse is still facing the dock after reload')
        key(ord('R')); key(ord('E'))
        until(lambda: '"quay_tag_reverse": false' in save(), 'turned the same board back')
        key(27)
    key(27)
    assert f'"{note}"' in save()
    for _ in range(3): key(ord('S'))
    key(13); key(ord('S')); key(ord('S')); key(13)
    assert proc.wait(timeout=8)==0
    return {'passed': True, 'release_window': True, 'route': mode, 'note_after_reload': note}

def run_lamp(method):
    scoop = method == 'scoop'
    key(ord('E'))
    key(ord('D')); key(ord('E'))
    assert '"lamp": false' in save()
    key(ord('A')); key(ord('E'))
    until(lambda: '"landing_branch_free": true' in save(), 'branch moved on the real water')
    if scoop:
        key(ord('A')); key(ord('E'))
        until(lambda: '"landing_in_net": true' in save(), 'wood settled in the submerged net')
    key(27); key(27)
    for _ in range(3): key(ord('S'))
    key(13); key(13)
    assert '"lamp": false' in save()
    key(ord('E')); key(ord('R')); key(ord('E'))
    until(lambda: f'"landing_method": "{method}"' in save(), 'actual route saved at the moment of landing')
    key(ord('E')); key(ord('S')); key(ord('E'))
    until(lambda: '"fiber"' in save(), 'checked the rope first')
    assert '"identified": false' in save()
    assert f'"dock_{method}"' in save()
    if scoop: assert '"hook": false' in save()
    # Ropes open a one-page observation. Escape returns to the water street.
    key(27); key(27)
    for _ in range(3): key(ord('S'))
    key(13); key(ord('S')); key(ord('S')); key(13)
    assert proc.wait(timeout=8)==0
    return {'passed': True, 'native_keys': True, 'resumed_at_water': True, 'route': method, 'checked_rope_first': True}

def run_target_switch():
    start=until(position,'apprentice checkpoint')
    key(ord('F'));key(ord('R'));key(13)
    until(lambda:'"dyeturn": true' in save(),'selected the cloth beside the nearer apprentice')
    assert position()==start
    key(27);key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'position':start,'turned_cloth_without_moving':True}

def run_workshop():
    key(ord('R'));key(13)
    until(lambda:'"dyeturn": true' in save(),'turned the back cloth')
    assert '"cloth_vine"' not in save()
    key(ord('D'));key(13)
    until(lambda:'"cloth_vine"' in save() and '"cloth_veil": "side"' in save(),'separate front clip reveals the pattern')
    key(27);key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'native_flip':True,'native_slide':True,'menu_exit':True}

def run_companion():
    start=until(follower,'companion is in the saved game')
    key(ord('D'),.28);key(27)
    moved=until(lambda:follower() if follower()!=start else (),'companion advanced')
    assert moved[0]>start[0]+8,(start,moved)
    for _ in range(3):key(ord('S'))
    key(13);key(13);key(27)
    assert follower()==moved,(follower(),moved)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'companion_before':start,'companion_after':moved,'native_resume_exact':True,'menu_exit':True}

def run_bridge():
    start=until(position,'bridge fixture')
    key(ord('R'));key(ord('D'),.31)
    until(lambda:'"two_knocks"' in save(),'heard both beats in listening mode')
    key(27)
    moved=until(lambda:position() if position()!=start else (),'WASD while listening')
    assert moved[0]>start[0]+20,(start,moved)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'native_listening':True,'walked_while_listening':True,'menu_exit':True}

def run_notebook():
    key(9);key(ord('S'));key(ord('R'));key(27);key(13)
    until(lambda:'"guide_note": "plank"' in save() and '"guide_target": "bridge"' in save(),'reader compared two discoveries and pinned an exact site')
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(13)
    until(lambda:'"guide_note": "plank"' in save() and '"room": "tea"' in save(),'continued at the notebook location')
    key(27)
    for _ in range(3):key(ord('S'))
    key(13);key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'native_comparison':True,'revisit':'plank','room':'tea','menu_exit':True}

def run_new_game():
    start=until(position,'new game')
    key(ord('H'));key(ord('H'));key(ord('H'));key(27)
    key(ord('G'));key(ord('H'));key(27)
    key(ord('G'));key(13)
    until(lambda:'"guide_target": "home"' in save(),'route guide usable')
    key(ord('G'));key(ord('S'));key(ord('S'));key(ord('S'));key(ord('S'));key(13)
    until(lambda:'"guide_target": "gauge"' in save(),'south-market route stored')
    key(ord('M'))
    until(lambda:'"show_minimap": false' in save(),'map folded and saved')
    key(ord('M'))
    until(lambda:'"show_minimap": true' in save(),'map shown and saved')
    key(ord('D'),.42)
    key(ord('W'),.32)
    key(27)
    after=until(lambda:position() if position()!=start else (), 'W and D change world coordinates')
    assert after[0]>start[0]+24 and after[1]<start[1]-22,(start,after)
    key(27)

    key(9); key(ord('D')); key(9)
    key(ord('A'),.28); key(ord('S'),.28); key(27)
    back=until(lambda:position() if position()!=after else (), 'A and S change world coordinates')
    assert back[0]<after[0]-8 and back[1]>after[1]+8,(after,back)
    for _ in range(3):key(ord('S'))
    key(13)
    time.sleep(.2)
    key(13)
    key(27)
    for _ in range(3):key(ord('S'))
    key(13)
    key(ord('S'));key(ord('S'));key(13)
    assert proc.wait(timeout=8)==0
    return {'passed':True,'windows_build':sys.getwindowsversion().build,'initial':start,'after_DW':after,'after_AS':back,'native_window_keys':True,'menu_exit':True}

try:
    hwnd=until(window,'window')
    verify_window(proc.pid)
    time.sleep(1.0)
    if sys.argv[4:] not in (["supper_wide"],["supper_tall"]):key(13)
    if ferry_walk:report=run_ferry_walk()
    elif not fixture:report=run_new_game()
    elif sys.argv[4:] in (["supper_wide"],["supper_tall"]):report=run_supper(sys.argv[4])
    elif sys.argv[4:] in (["talk_wide"],["talk_tall"]):report=run_conversation(sys.argv[4])
    elif sys.argv[4:] in (["chart_wide"],["chart_tall"]):report=run_town_map(sys.argv[4])
    elif sys.argv[4:] in (["court_cloth"],["court_basket"],["court_resume"]):report=run_court(sys.argv[4])
    elif sys.argv[4:] in (["hinge_rope"], ["hinge_hook"], ["hinge_tea"], ["hinge_resume"]):report=run_hinge(sys.argv[4])
    elif sys.argv[4:] in (["channel"], ["channel_west"], ["channel_south"]):report=run_channel(sys.argv[4])
    elif sys.argv[4:] in (["quay_tag"], ["quay_window"], ["quay_compare"]):report=run_inner_quay(sys.argv[4])
    elif sys.argv[4:] in (["hook"], ["scoop"]):report=run_lamp(sys.argv[4])
    elif sys.argv[4:]==["notebook"]:report=run_notebook()
    elif sys.argv[4:]==["bridge"]:report=run_bridge()
    elif sys.argv[4:]==["companion"]:report=run_companion()
    elif sys.argv[4:]==["mark"]:report=run_mark()
    elif sys.argv[4:]==["focus"]:report=run_target_switch()
    elif sys.argv[4:]==["shed"]:report=run_net_shed()
    elif sys.argv[4:]==["knots"]:report=run_net_shed(table=True)
    elif sys.argv[4:]==["sketch"]:report=run_sketch()
    elif sys.argv[4:]==["loft"]:report=run_gallery()
    elif sys.argv[4:]==["dye"]:report=run_workshop()
    else:report=run_chapter()
    report['test_desktop']=private_desktop
    (folder/'native-result.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(report)
finally:
    if proc.poll() is None:proc.terminate();proc.wait(timeout=8)
