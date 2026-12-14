"""Add lynx to the installed runner without changing its storage checks."""
from pathlib import Path
src = Path('/usr/lib/omamobile-fp/omamobile-fp-chroot').read_text()
match = '    *google,gs201-panther*) echo panther ;;'
case = '  panther)\n'
if src.count(match) != 1 or src.count(case) != 1 or 'gs201-lynx' in src:
    raise SystemExit('Check the installed fingerprint runner before adapting it')
profile = '''  lynx)
    TA=g7.app
    KEYMINT=/vendor/bin/hw/android.hardware.security.keymint-service.trusty
    PANEL=1080x2400 PANEL_HZ=60 PANEL_STATE=on LHBM_FIRST=0
    PANEL_NAME=sdc-s6e3fc5 MAP_STORES=0
    TOUCH_NAME="Goodix Berlin Capacitive TouchScreen" ;;
'''
print(src.replace(match, '    *google,gs201-lynx*) echo lynx ;;\n' + match)
      .replace(case, profile + case), end='')
