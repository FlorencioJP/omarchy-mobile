"""Bound each startup stage. A hung child must not keep the watchdog alive."""
import fcntl
import os
from pathlib import Path
import struct
import subprocess
import sys
import time

assert os.uname().release == '7.3.0-rc6-omamobile-lynx-aoc1'
assert 'androidboot.slot_suffix = "_b"' in Path('/proc/bootconfig').read_text()
def linked():
    return (Path('/run/lynx/standalone').exists() or
            Path('/sys/class/net/usb0/carrier').read_text().strip() == '1')

assert linked()
assert sys.argv[1] in ('aoc', 'pci', 'radio', 'scan', 'join', 'desktop', 'bt', 'parts', 'sensors', 'gnss')
Path('/run/lynx/tried-' + sys.argv[1]).mkdir()
with open('/dev/watchdog0', 'wb', buffering=0) as wd:
    timeout = fcntl.ioctl(wd, 0xc0045706, struct.pack('i', 15))
    assert struct.unpack('i', timeout)[0] == 15
    print('watchdog 15s', flush=True)
    end = time.monotonic() + 55
    child = subprocess.Popen(['bash', '/run/lynx/stage', sys.argv[1]])
    while child.poll() is None:
        if time.monotonic() > end or not linked():
            sys.exit('Stop feeding watchdog')
        wd.write(b'1')
        time.sleep(0.5)
    fcntl.ioctl(wd, 0x80045704, struct.pack('i', 1))
    wd.write(b'V')
    print('watchdog disabled', flush=True)
    sys.exit(child.returncode)
