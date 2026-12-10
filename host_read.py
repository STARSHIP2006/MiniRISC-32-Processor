#!/usr/bin/env python3
"""Read the 6x6 smoothed image from the Nexys board. Usage: python3 host_read.py COMx|/dev/ttyUSBx"""
import sys, serial
port = serial.Serial(sys.argv[1], 115200, timeout=3)
buf = b''
while True:
    buf += port.read(64)
    i = buf.find(b'\xaa\x55')
    if i >= 0 and len(buf) >= i + 38:
        px = list(buf[i+2:i+38]); break
    if not buf: sys.exit("no data - check port / bitstream / reset")
for r in range(6): print(*[f"{v:3d}" for v in px[6*r:6*r+6]])
