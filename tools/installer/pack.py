import gzip, struct, os, sys
game = r'D:/PROJECTS/BEYBLADEX/build/BeybladeX.exe'
stub = r'D:/PROJECTS/BEYBLADEX/tools/installer/out/BeybladeX-Setup.exe'
out  = r'D:/PROJECTS/BEYBLADEX/build/BeybladeX-Setup.exe'
data = open(game, 'rb').read()
gz = gzip.compress(data, 6)
with open(out, 'wb') as f:
    f.write(open(stub, 'rb').read())
    f.write(gz)
    f.write(struct.pack('<q', len(gz)))
    f.write(b'BXYPAY01')
print('payload MB', round(len(gz)/1e6,1), '-> ', out, round(os.path.getsize(out)/1e6,1), 'MB')
