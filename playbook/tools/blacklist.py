#!/usr/bin/env python3
"""Manage mw3/blacklist.txt (hashes only). Usage: blacklist.py add <steamid|steamid64|ip[:port]|hostname> ...  |  count"""
import sys, re, os
LIST = os.environ.get('BLACKLIST', '/home/claude/garrysmod-files/mw3/blacklist.txt')
def tobit(x):
    x &= 0xffffffff
    return x - (1 << 32) if x >= 1 << 31 else x
def h(s, m, z):
    v = z
    for c in s.encode():
        v = tobit(v * m + c)
    return '%08x' % (v & 0xffffffff)
def key(t, s): return h(t + s, 33, 5381) + h(t + s, 131, 7919)
def keys(arg):
    a = arg.strip()
    out = []
    m = re.fullmatch(r'STEAM_[01]:([01]):(\d+)', a, re.I)
    if m:
        x, y = int(m.group(1)), int(m.group(2))
        out += ['p' + 'STEAM_%d:%d:%d' % (z, x, y) for z in (0, 1)]
        out.append('p%d' % (76561197960265728 + y * 2 + x))
    elif re.fullmatch(r'7656\d{13}', a):
        n = int(a) - 76561197960265728
        x, y = n & 1, n >> 1
        out += ['p' + 'STEAM_%d:%d:%d' % (z, x, y) for z in (0, 1)] + ['p' + a]
    elif re.fullmatch(r'\d+\.\d+\.\d+\.\d+(:\d+)?', a):
        out.append('s' + a.split(':')[0])
    else:
        out.append('h' + a.lower())
    return out
if __name__ == '__main__':
    cur = open(LIST).read().split() if os.path.exists(LIST) else []
    if sys.argv[1] == 'add':
        for arg in sys.argv[2:]:
            for k in keys(arg):
                kk = key(k[0], k[1:])
                if kk not in cur: cur.append(kk)
        open(LIST, 'w', newline='\n').write('\n'.join(cur) + ('\n' if cur else ''))
    print(len(cur), 'entries')
