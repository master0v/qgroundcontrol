#!/usr/bin/env python3
"""Write the glider indicators into QGCNext's settings. QGCNext must be closed. Usage: qgcnext/indicators.py
Colors use the raw values (m/s, percent), whatever units are shown. N limits need N + 1 colors, lowest first."""
import os, re, subprocess, sys
if subprocess.run(['pgrep', '-x', 'QGCNext'], capture_output=True).returncode == 0: sys.exit('close QGCNext first')
F = os.path.expanduser('~/.config/qgroundcontrol.com/QGCNext.ini'); W, RED, AMBER, GREEN = '#ffffff', '#ff5a5a', '#ffb84d', '#5ee07a'
PANELS = {   # settings group: columns of (fact group, fact, label, icon, limits, colors)
    'TelemetryBarUserSettings': [
    [('Vehicle', 'AirSpeed', 'Airspeed', 'dashboard.svg', [3, 8, 9], [W, RED, AMBER, W]),       # under 3 it is on the ground; the stall is probably under 7.5
     ('Vehicle', 'ClimbRate', 'Vario', 'swap.svg', [-1.5, 0.3], [AMBER, W, GREEN]),              # with soaring on: movement of the air
     ('Vehicle', 'AltitudeRelative', 'Height', 'arrow-thin-up.svg'),
     ('DistanceSensor', 'RotationPitch270', 'Laser', 'arrow-base-down.svg'),
     ('Vehicle', 'ThrottlePct', 'Throttle', 'bolt.svg')]],
    'TelemetryBarTopRight': [
    [('Battery0', 'FlightLeft', 'Left', 'timer.svg', [1, 5], [RED, AMBER, W]),                   # minutes to 30% battery
     ('Battery0', 'FlightReserve', 'Reserve', 'battery-low.svg', [2], [RED, W])]],               # minutes from 30% to 10%
    'TelemetryBarBottomLeft': [
    [('Vehicle', 'DistanceToHome', 'Home', 'home.svg'),
     ('Wind', 'Speed', 'Wind', 'cloud.svg'),
     ('Vehicle', 'FlightTime', 'Time', 'time.svg')]]}
s = open(F, encoding='utf-8', errors='surrogateescape').read()
for name, columns in PANELS.items():
    o = [f'[{name}-1]']                                                                          # 1 = fixed wing
    for c, rows in enumerate(columns, 1):
        for r, (group, fact, text, icon, *rng) in enumerate(rows, 1):
            k = f'columns\\{c}\\rows\\{r}\\'
            o += [f'{k}factGroupName={group}', f'{k}factName={fact}', f'{k}icon={icon}', f'{k}rangeType={1 if rng else 0}', f'{k}showUnits=true', f'{k}text={text}']
            if rng: o += [f'{k}rangeValues=' + ', '.join(map(str, rng[0])), f'{k}rangeColors=' + ', '.join(rng[1])]
        o.append(f'columns\\{c}\\rows\\size={len(rows)}')
    o += [f'columns\\size={len(columns)}', 'fontSize=3', f'rowCount={max(map(len, columns))}', 'version=1']
    new = '\n'.join(o) + '\n'
    s, n = re.subn(r'\[' + name + r'-1\]\n.*?(?=\n\[|\Z)', lambda m: new, s, flags=re.S)
    if not n: s = s.rstrip('\n') + '\n\n' + new
# mAh a minute in level laps, flight 2 (2026-12-24): where Left and Reserve start before live use takes over
glider = '[Glider]\ncruiseMahPerMinute=55\n'
s, n = re.subn(r'\[Glider\]\n.*?(?=\n\[|\Z)', lambda m: glider, s, flags=re.S)
if not n: s = s.rstrip('\n') + '\n\n' + glider
open(F, 'w', encoding='utf-8', errors='surrogateescape').write(s); print('indicators written')
