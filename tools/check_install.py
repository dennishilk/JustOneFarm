#!/usr/bin/env python3
"""Run the same behavioral suite against the actual unpacked install archive."""
import pathlib,shutil,subprocess,sys,zipfile,re
root=pathlib.Path(__file__).resolve().parents[1]
version=re.search(r'^## Version: (.+)$',(root/'JustOneFarm/JustOneFarm.toc').read_text(),re.M)[1]
archive=root.parent/f'deliverables/JustOneFarm-v{version}.zip'
target=root/'build/install-test'
if target.exists():shutil.rmtree(target)
target.mkdir(parents=True)
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    assert all(n.startswith('JustOneFarm/') and '..' not in n.split('/') for n in z.namelist())
    for name in z.namelist():
        source=root/('LICENSE' if name=='JustOneFarm/LICENSE' else name)
        assert z.read(name)==source.read_bytes(),name
    z.extractall(target)
for folder in ['tests','tools']:
    shutil.copytree(root/folder,target/folder,ignore=shutil.ignore_patterns('__pycache__'))
result=subprocess.run([sys.executable,str(target/'tools/run_lua.py')],capture_output=True,text=True)
(root/'tests/install-lua54-output.txt').write_text(result.stdout+result.stderr)
if result.returncode:print(result.stdout+result.stderr);raise SystemExit(result.returncode)
print(result.stdout.splitlines()[-1]+' · unpacked install archive')
if len(sys.argv)>1:
    lua=pathlib.Path(sys.argv[1]).resolve()
    result=subprocess.run([str(lua),'tests/suite.lua'],cwd=target,capture_output=True,text=True)
    (root/'tests/install-lua51-output.txt').write_text(result.stdout+result.stderr)
    if result.returncode:print(result.stdout+result.stderr);raise SystemExit(result.returncode)
    print(result.stdout.splitlines()[-1]+' · unpacked install archive')
