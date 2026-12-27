import base64,struct,zstandard as z
from pathlib import Path
for f in Path('art').glob('*.bin'):
 b=f.read_bytes();i=0;j=0;n=0
 while i<len(b):
  v,t=struct.unpack_from('<HH',b,i);n+=t;i+=7+6*(v+t)
 assert i==len(b) and n<60000,(f,n)
 code=base64.b64encode(z.ZstdCompressor(level=14).compress(b)).decode()
 Path('src/Assets',f.stem+'.luau').write_text('return "'+code+'"\n')
 print(f.stem,n,len(code))

