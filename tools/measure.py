"""Run the unmodified Win64 export in a rendered window; keep profiling outside the PCK."""
import csv
import ctypes
from ctypes import wintypes
import json
import math
import os
from pathlib import Path
import subprocess
import sys
import time

from quiet_windows import enter_test_desktop, verify_window

private_desktop = enter_test_desktop()
root = Path(__file__).resolve().parents[1]
binary = Path(sys.argv[3]).resolve() if len(sys.argv)>3 else root / 'release' / 'WangGui_ADV.exe'
folder = root / '实机'
folder.mkdir(exist_ok=True)
run_id = sys.argv[1]
data = folder / (run_id + '.csv')
resolution = sys.argv[2] if len(sys.argv)>2 else "1280x720"
data.parent.mkdir(parents=True,exist_ok=True)
sentinel = Path(str(data)+'.ready')
if data.exists() or sentinel.exists():
    raise SystemExit('Choose a fresh run ID')
info = subprocess.STARTUPINFO()
info.dwFlags |= subprocess.STARTF_USESHOWWINDOW
info.wShowWindow = 4
env = dict(os.environ)
args = [str(binary), '--single-window', '--resolution',resolution,'--log-file',str(folder/(run_id+'.log')),'--','--frame-test',str(data)]
if os.environ.get('WANGGUI_BENCH_OFFSCREEN')=='1':
    args[1:1]=['--position','24000,24000']
start = time.perf_counter()
proc = subprocess.Popen(args, cwd=binary.parent, startupinfo=info, env=env)
first = None
while proc.poll() is None:
    elapsed = time.perf_counter()-start
    if first is None and sentinel.exists():
        first=elapsed
        verify_window(proc.pid)
    if elapsed>600:
        proc.terminate()
        proc.wait()
        raise SystemExit('Timeout. Inspect '+str(folder/(run_id+'.log')))
    time.sleep(.008)
if not data.exists():
    raise SystemExit('Export did not run benchmark, exit '+str(proc.returncode)+'; inspect '+str(folder/(run_id+'.log')))
meta = json.loads(Path(str(data)+'.json').read_text(encoding='utf8'))
with data.open(encoding='utf8') as handle:
    rows = [(r['phase'],int(r['elapsed_us'])/1000) for r in csv.DictReader(handle)]
def stats(times):
    sort = sorted(times)
    at = lambda q: round(sort[math.ceil(q*len(sort))-1],2)
    return dict(frames=len(times), mean_fps=round(1000*len(times)/sum(times),2),p95_ms=at(.95),p99_ms=at(.99),max_ms=at(1),over_33_33_ms=sum(t>100/3 for t in times),over_50_ms=sum(t>50 for t in times))
meta['process_to_first_frame_ms'] = round(first*1000,1) if first is not None else None
meta['requested_resolution'] = resolution
meta['test_desktop'] = private_desktop
expected_size = "(" + resolution.replace("x", ",") + ")"
actual_sizes = [event["size_px"] for event in meta.get("window_history", [])] or [meta["window"]]
meta['matches_requested_resolution'] = all(size.replace(" ", "") == expected_size for size in actual_sizes)
meta['offscreen_window'] = os.environ.get('WANGGUI_BENCH_OFFSCREEN')=='1'
k32=ctypes.WinDLL('kernel32',use_last_error=True)
clock_fields=[wintypes.FILETIME() for _ in range(4)]
if not k32.GetProcessTimes(wintypes.HANDLE(proc._handle),*(ctypes.byref(field) for field in clock_fields)):
    raise ctypes.WinError(ctypes.get_last_error())
def ticks(field):
    return (field.dwHighDateTime<<32) | field.dwLowDateTime
meta['process_cpu_s'] = round((ticks(clock_fields[2])+ticks(clock_fields[3]))/10_000_000,3)
meta['all'] = stats([x for _,x in rows])
meta['phases'] = {k:stats([t for p,t in rows if p==k]) for k in dict(rows)}
meta['slowest_frames'] = sorted(rows,key=lambda r:-r[1])[:8]
(folder/(run_id+'-summary.json')).write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps({k:v for k,v in meta.items() if k!='phases'},ensure_ascii=False))
sys.exit(1 if proc.returncode or meta['errors'] else 0)

