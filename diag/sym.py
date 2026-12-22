import re, subprocess, sys, bisect
log = open('logs/about-cdb.log', errors='replace').read()
libs = []
for path, base in re.findall(r'\[scion\] (\S+?): x86_64 at ([0-9a-f]{16})', log):
    syms = []
    for l in subprocess.run([r'C:\Program Files\LLVM\bin\llvm-nm.exe', '-n', '--defined-only', path], capture_output=True, text=True).stdout.splitlines():
        p = l.split(' ', 2)
        if len(p) == 3 and p[1] in 'tT': syms.append((int(p[0], 16), p[2]))
    libs.append((int(base, 16), path.replace('\\', '/').split('/')[-1], syms))
libs.sort()
frames = re.findall(r'  00000001`00([0-9a-f]{6})\s*$', log.split('\nCRASH', 1)[1], re.M)
for f in frames[:40]:
    a = 0x100000000 + int(f, 16)
    base, name, syms = [x for x in libs if x[0] <= a][-1]
    i = bisect.bisect(syms, (a - base, chr(0x10ffff))) - 1
    print(f, name, syms[i][1] + '+' + hex(a - base - syms[i][0]) if i >= 0 else '?')
