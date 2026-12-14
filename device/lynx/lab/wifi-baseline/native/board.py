"""Generate board-2.bin only for the endpoint found on this phone."""
from pathlib import Path
import struct

pci, = [p for p in Path('/sys/bus/pci/devices').iterdir()
        if (p/'vendor').read_text().strip() == '0x17cb'
        and (p/'device').read_text().strip() == '0x1103']
def field(key):
    return f'{int((pci/key).read_text(), 16):04x}'

def pad(data):
    return data + bytes(-len(data) % 4)

def entry(tag, data):
    return struct.pack('<II', tag, len(data)) + pad(data)

name = ('bus=pci,vendor=17cb,device=1103,subsystem-vendor=' + field('subsystem_vendor')
        + ',subsystem-device=' + field('subsystem_device') + ',qmi-chip-id=2,qmi-board-id=255')
board = Path('bdwlan.elf').read_bytes()
assert len(board) == 60016
payload = pad(b'QCA-ATH11K-BOARD\0')
for variant in (',variant=google,gs201-lynx', ''):
    payload += entry(0, entry(0, (name + variant).encode()) + entry(1, board))
Path('fw/ath11k/WCN6855/hw2.1/board-2.bin').write_bytes(payload)
