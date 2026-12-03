"""Run rendered Windows QA on a private desktop. The interactive desktop is never switched."""
import ctypes
from ctypes import wintypes as w
import msvcrt
import os
import subprocess
import sys
import tempfile
import uuid

user = ctypes.WinDLL('user32', use_last_error=True)
kernel = ctypes.WinDLL('kernel32', use_last_error=True)
CALLBACK = ctypes.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)

class Startup(ctypes.Structure):
    _fields_ = [('cb',w.DWORD),('reserved',w.LPWSTR),('desktop',w.LPWSTR),('title',w.LPWSTR),
                ('x',w.DWORD),('y',w.DWORD),('xsize',w.DWORD),('ysize',w.DWORD),
                ('xcount',w.DWORD),('ycount',w.DWORD),('fill',w.DWORD),('flags',w.DWORD),
                ('show',w.WORD),('reserved2size',w.WORD),('reserved2',ctypes.c_void_p),
                ('stdin',w.HANDLE),('stdout',w.HANDLE),('stderr',w.HANDLE)]

class Process(ctypes.Structure):
    _fields_ = [('process',w.HANDLE),('thread',w.HANDLE),('pid',w.DWORD),('tid',w.DWORD)]

def api(dll,name,result,*arguments):
    fn=getattr(dll,name)
    fn.restype=result
    fn.argtypes=arguments
    return fn

create_desktop=api(user,'CreateDesktopW',w.HANDLE,w.LPCWSTR,w.LPCWSTR,ctypes.c_void_p,w.DWORD,w.DWORD,ctypes.c_void_p)
close_desktop=api(user,'CloseDesktop',w.BOOL,w.HANDLE)
thread_desktop=api(user,'GetThreadDesktop',w.HANDLE,w.DWORD)
tid=api(kernel,'GetCurrentThreadId',w.DWORD)
object_info=api(user,'GetUserObjectInformationW',w.BOOL,w.HANDLE,ctypes.c_int,ctypes.c_void_p,w.DWORD,ctypes.POINTER(w.DWORD))
input_desktop=api(user,'OpenInputDesktop',w.HANDLE,w.DWORD,w.BOOL,w.DWORD)
enumerate_windows=api(user,'EnumDesktopWindows',w.BOOL,w.HANDLE,CALLBACK,w.LPARAM)
window_owner=api(user,'GetWindowThreadProcessId',w.DWORD,w.HWND,ctypes.POINTER(w.DWORD))
visible=api(user,'IsWindowVisible',w.BOOL,w.HWND)
create_process=api(kernel,'CreateProcessW',w.BOOL,w.LPCWSTR,w.LPWSTR,ctypes.c_void_p,ctypes.c_void_p,w.BOOL,w.DWORD,ctypes.c_void_p,w.LPCWSTR,ctypes.POINTER(Startup),ctypes.POINTER(Process))
wait=api(kernel,'WaitForSingleObject',w.DWORD,w.HANDLE,w.DWORD)
exit_code=api(kernel,'GetExitCodeProcess',w.BOOL,w.HANDLE,ctypes.POINTER(w.DWORD))
close_handle=api(kernel,'CloseHandle',w.BOOL,w.HANDLE)

def current_desktop():
    handle=thread_desktop(tid())
    name=ctypes.create_unicode_buffer(256)
    used=w.DWORD()
    if not object_info(handle,2,name,ctypes.sizeof(name),ctypes.byref(used)):
        raise ctypes.WinError(ctypes.get_last_error())
    return name.value

def visible_windows(desktop,pid):
    matches=[]
    @CALLBACK
    def visit(hwnd,_):
        owner=w.DWORD()
        window_owner(hwnd,ctypes.byref(owner))
        if pid==owner.value and visible(hwnd):matches.append(hwnd)
        return True
    if not enumerate_windows(desktop,visit,0):
        raise ctypes.WinError(ctypes.get_last_error())
    return matches

def verify_window(pid):
    local=thread_desktop(tid())
    if not current_desktop().startswith('WangGuiQA_') or not visible_windows(local,pid):
        raise RuntimeError('Rendered test window is missing from the private test desktop')
    interactive=input_desktop(0,False,0x41)
    if not interactive:raise ctypes.WinError(ctypes.get_last_error())
    try:
        if visible_windows(interactive,pid):raise RuntimeError('Test window appeared on the interactive desktop')
    finally:
        close_desktop(interactive)

def run_private(argv):
    name='WangGuiQA_'+uuid.uuid4().hex
    desktop=create_desktop(name,None,None,0,0x00C3,None)
    if not desktop:raise ctypes.WinError(ctypes.get_last_error())
    try:
        with open(os.devnull,'rb') as src,tempfile.TemporaryFile(mode='w+b') as log:
            hin=msvcrt.get_osfhandle(src.fileno())
            hout=msvcrt.get_osfhandle(log.fileno())
            for handle in (hin,hout):os.set_handle_inheritable(handle,True)
            si=Startup();si.cb=ctypes.sizeof(si);si.desktop=name;si.flags=0x100
            si.stdin=hin;si.stdout=hout;si.stderr=hout
            proc=Process()
            cmd=ctypes.create_unicode_buffer(subprocess.list2cmdline(argv))
            if not create_process(None,cmd,None,None,True,0x08000000,None,None,ctypes.byref(si),ctypes.byref(proc)):
                raise ctypes.WinError(ctypes.get_last_error())
            close_handle(proc.thread)
            try:
                if wait(proc.process,0xffffffff)!=0:raise ctypes.WinError(ctypes.get_last_error())
                code=w.DWORD()
                if not exit_code(proc.process,ctypes.byref(code)):raise ctypes.WinError(ctypes.get_last_error())
            finally:
                close_handle(proc.process)
            log.seek(0);sys.stdout.buffer.write(log.read())
            return code.value
    finally:
        close_desktop(desktop)

def enter_test_desktop():
    name=current_desktop()
    if name.startswith('WangGuiQA_'):return name
    raise SystemExit(run_private([sys.executable,'-X','utf8',*sys.argv]))

if __name__=='__main__':
    if len(sys.argv)<2:raise SystemExit('Pass the executable and its arguments.')
    raise SystemExit(run_private(sys.argv[1:]))
