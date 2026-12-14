"""Summarize the local GNSS stream without retaining coordinates."""
import functools
import operator
import socket
import sys
import time

end = time.monotonic() + int(sys.argv[1])
samples = fixes = used = visible = signal = 0
with socket.socket(socket.AF_UNIX) as sock:
    sock.connect('/run/omamobile-gnss/nmea.sock')
    sock.settimeout(4)
    buf = b''
    while time.monotonic() < end:
        try:
            chunk = sock.recv(8192)
        except TimeoutError:
            continue
        if not chunk:
            break
        buf += chunk
        while b'\n' in buf:
            line, buf = buf.split(b'\n', 1)
            data, _, crc = line.strip().partition(b'*')
            if not data.startswith(b'$') or len(crc) != 2:
                continue
            if b'%02X' % functools.reduce(operator.xor, data[1:], 0) != crc.upper():
                continue
            f = data.split(b',')
            if f[0].endswith(b'GSV') and len(f) >= 4 and f[3].isdigit():
                visible = max(visible, int(f[3]))
                for snr in f[7::4]:
                    if snr.isdigit():
                        signal = max(signal, int(snr))
            if f[0].endswith(b'GGA') and len(f) >= 8:
                samples += 1
                if f[7].isdigit():
                    used = max(used, int(f[7]))
                if f[6] in (b'1', b'2', b'4', b'5') and f[2] and f[4]:
                    fixes += 1
                if samples == 1 or samples % 15 == 0:
                    print(samples, fixes, used, visible, signal, flush=True)
print('GGA, fixes, max used, max in view per system, peak signal:', samples, fixes, used, visible, signal)
