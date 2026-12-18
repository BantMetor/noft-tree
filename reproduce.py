from pathlib import Path
import os,sys,subprocess as sp
os.chdir(Path(__file__).resolve().parent)
Path('build').mkdir(exist_ok=True)
exe=Path('build/noft.exe')
sp.run([os.getenv('CXX','g++'),'-std=c++17','-O2','-Wall','-Wextra','src/noft.cpp','-o',str(exe)],check=True)
out=sp.check_output([exe],input=Path('tests/example.in').read_bytes())
if out.split()!=Path('tests/example.out').read_bytes().split():raise RuntimeError('example mismatch')
for name,file in [('tests/test.py','fullcheck'),('tests/theory.py','theory'),('benchmarks/stress.py','stress')]:
    if file=='stress' and '--bench' not in sys.argv:continue
    result=sp.check_output([sys.executable,name],text=True)
    print(result,end='')
    Path('build/'+file+'.txt').write_text(result,encoding='utf8')
if '--pdf' in sys.argv:
    import typst
    for lang in ['en','zh']:typst.compile('papers/'+lang+'.typ',output='build/'+lang+'.pdf')
