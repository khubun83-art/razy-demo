"""Runs the learner's Python inside the app, one program at a time."""
import asyncio
import ctypes
import os
import queue
import sys
import threading
import traceback

MAX_OUTPUT = 20_000

_lock = threading.Lock()
_output = ''
_thread = None
_token = ''
_input = queue.Queue()
_loops = []


class _Writer:
    encoding = 'utf-8'

    def write(self, text):
        global _output
        with _lock:
            _output = (_output + str(text))[-MAX_OUTPUT:]
        return len(text)

    def flush(self):
        pass

    def isatty(self):
        return False


class _Reader:
    """input() waits for a line typed in the app."""

    def readline(self, *args):
        line = _input.get()
        return '' if line is None else line + '\n'


class _Policy(asyncio.DefaultEventLoopPolicy):
    """Remembers event loops, so a running bot can be stopped."""

    def new_event_loop(self):
        loop = super().new_event_loop()
        _loops.append(loop)
        return loop


def _execute(code):
    try:
        exec(compile(code, 'main.py', 'exec'), {'__name__': '__main__'})
        print('\n[จบการทำงาน]')
    except (KeyboardInterrupt, asyncio.CancelledError):
        print('\n[หยุดแล้ว]')
    except SystemExit:
        print('\n[จบการทำงาน]')
    except BaseException as error:
        # Leave out this file's own frame from the traceback.
        traceback.print_exception(type(error), error, error.__traceback__.tb_next)


def start(code, token):
    """Returns False while an earlier program is still running."""
    global _output, _thread, _token, _input
    if running():
        stop()
        if running():
            return False
    with _lock:
        _output = ''
    _token = token
    _input = queue.Queue()
    _loops.clear()
    if token:
        os.environ['DISCORD_TOKEN'] = token
    else:
        os.environ.pop('DISCORD_TOKEN', None)
    try:
        import certifi
        os.environ['SSL_CERT_FILE'] = certifi.where()
    except ImportError:
        pass
    sys.stdout = sys.stderr = _Writer()
    sys.stdin = _Reader()
    asyncio.set_event_loop_policy(_Policy())
    _thread = threading.Thread(target=_execute, args=(code,), daemon=True)
    _thread.start()
    return True


def send(line):
    print(line)
    _input.put(line)


def stop():
    if not running():
        return
    _input.put(None)
    for loop in list(_loops):
        if loop.is_running():
            loop.call_soon_threadsafe(
                lambda loop=loop: [t.cancel() for t in asyncio.all_tasks(loop)])
    _thread.join(2)
    if running():
        # A plain loop such as `while True` has to be interrupted.
        ctypes.pythonapi.PyThreadState_SetAsyncExc(
            ctypes.c_ulong(_thread.ident), ctypes.py_object(KeyboardInterrupt))
        _thread.join(2)


def running():
    return _thread is not None and _thread.is_alive()


def output():
    with _lock:
        text = _output
    return text.replace(_token, '<DISCORD_TOKEN>') if _token else text
