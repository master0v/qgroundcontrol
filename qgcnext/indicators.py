#!/usr/bin/env python3
"""Write the glider indicators into QGCNext's settings. QGCNext must be closed. Usage: qgcnext/indicators.py
Colors use the raw values (m/s, percent), whatever units are shown. N limits need N + 1 colors, lowest first."""
import os, re, subprocess, sys
if subprocess.run(['pgrep', '-x', 'QGCNext'], capture_output=True).returncode == 0: sys.exit('close QGCNext first')
F = os.path.expanduser('~/.config/qgroundcontrol.com/QGCNext.ini'); W, RED, AMBER, GREEN = '#ffffff', '#ff5a5a', '#ffb84d', '#5ee07a'
COLUMNS = [
    [('Vehicle', 'AirSpeed', 'Airspeed', 'dashboard.svg', [3, 8, 9], [W, RED, AMBER, W]),       # under 3 it is on the ground; the stall is probably under 7.5
     ('Vehicle', 'AltitudeRelative', 'Height', 'arrow-thin-up.svg'),
     ('DistanceSensor', 'RotationPitch270', 'Laser', 'arrow-base-down.svg')],
    [('Vehicle', 'ClimbRate', 'Vario', 'swap.svg', [-1.5, 0.3], [AMBER, W, GREEN]),              # with soaring on: movement of the air
     ('Vehicle', 'ThrottlePct', 'Throttle', 'bolt.svg'),
     ('Battery0', 'PercentRemaining', 'Battery', 'battery-half.svg', [15, 30], [RED, AMBER, W])],
    [('Vehicle', 'DistanceToHome', 'Home', 'home.svg'),
     ('Wind', 'Speed', 'Wind', 'cloud.svg'),
     ('Vehicle', 'FlightTime', 'Time', 'time.svg')]]
o = []
for c, rows in enumerate(COLUMNS, 1):
    for r, (group, fact, text, icon, *rng) in enumerate(rows, 1):
        k = f'columns\\{c}\\rows\\{r}\\'
        o += [f'{k}factGroupName={group}', f'{k}factName={fact}', f'{k}icon={icon}', f'{k}rangeType={1 if rng else 0}', f'{k}showUnits=true', f'{k}text={text}']
        if rng: o += [f'{k}rangeValues=' + ', '.join(map(str, rng[0])), f'{k}rangeColors=' + ', '.join(rng[1])]
    o.append(f'columns\\{c}\\rows\\size={len(rows)}')
o += [f'columns\\size={len(COLUMNS)}', 'fontSize=3', f'rowCount={len(COLUMNS[0])}', 'version=1']
s = open(F, encoding='utf-8', errors='surrogateescape').read(); new = '[TelemetryBarUserSettings-1]\n' + '\n'.join(o) + '\n\n'
s, n = re.subn(r'\[TelemetryBarUserSettings-1\]\n.*?(?=\n\[|\Z)', lambda m: new.rstrip('\n') + '\n', s, flags=re.S)
if not n: s = s.rstrip('\n') + '\n\n' + new
open(F, 'w', encoding='utf-8', errors='surrogateescape').write(s); print('indicators written')
