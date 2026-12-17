#!/usr/bin/env python3
"""Build reproducible local archives; publication is a separate CI job."""
import pathlib,zipfile,hashlib,json,re
root=pathlib.Path(__file__).resolve().parents[1]
out=root.parent/'deliverables';out.mkdir(exist_ok=True)
version=re.search(r'^## Version: (.+)$',(root/'JustOneFarm/JustOneFarm.toc').read_text(),re.M)[1]
install=out/f'JustOneFarm-v{version}.zip'
source=out/f'JustOneFarm-v{version}-Source.zip'
copy=out/f'JustOneFarm-v{version}-CurseForge-Texte.zip'
def write(z,path,name):
 info=zipfile.ZipInfo(str(name).replace('\\','/'),(1980,1,1,0,0,0))
 info.compress_type=zipfile.ZIP_DEFLATED
 info.create_system=3
 info.external_attr=0o100644<<16
 z.writestr(info,path.read_bytes(),compresslevel=9)
with zipfile.ZipFile(copy,'w',zipfile.ZIP_DEFLATED) as z:
 for name in ['CURSEFORGE.de.md','CURSEFORGE.en.md','CURSEFORGE-PUBLISH.md','RELEASE-NOTES.de.md','RELEASE-NOTES.en.md']:
  write(z,root/'docs'/name,name)
with zipfile.ZipFile(copy) as z:assert z.testzip() is None
with zipfile.ZipFile(install,'w',zipfile.ZIP_DEFLATED) as z:
 for path in sorted((root/'JustOneFarm').rglob('*')):
  if path.is_file() and (path.suffix in {'.lua','.toc','.tga'} or path.name=='ASSET-NOTICE.txt' or 'Licenses' in path.parts):write(z,path,path.relative_to(root))
 write(z,root/'LICENSE','JustOneFarm/LICENSE')
with zipfile.ZipFile(install) as z:
 assert z.testzip() is None
 names=z.namelist();assert 'JustOneFarm/JustOneFarm.toc' in names
 assert all(n.startswith('JustOneFarm/') and '..' not in n and not n.endswith('/') for n in names)
 assert all('/tests/' not in n and '/docs/' not in n and '/.git/' not in n for n in names)
 toc=z.read('JustOneFarm/JustOneFarm.toc').decode()
 for line in toc.splitlines():
  if line.endswith('.lua'):assert 'JustOneFarm/'+line.replace('\\','/') in names
 assert 'JustOneFarm/Assets/DeveloperAvatar.tga' in names
 assert not any('DeveloperPortrait' in name for name in names)
 assert 'JustOneFarm/Assets/ASSET-NOTICE.txt' in names
 assert 'JustOneFarm/Licenses/DisenchantForever-MIT.txt' in names
 count=len(names)
(root/'docs/PACKAGE-CHECK.txt').write_text(f'Install ZIP checked: {install.name}\nFiles: {count}\nSingle root: JustOneFarm/\nTOC paths: all present\nCRC: passed\nNo development files or screenshots\nReproducible file metadata: fixed ZIP timestamps and permissions\nIn-game testing is user-reported separately in TEST-REPORT.md\n')
with zipfile.ZipFile(source,'w',zipfile.ZIP_DEFLATED) as z:
 for path in sorted(root.rglob('*')):
  if not path.is_file():continue
  relative=path.relative_to(root)
  if any(part in {'.git','research','__pycache__','build','dist','deliverables','WTF','SavedVariables','.idea','.vscode'} for part in relative.parts):continue
  if path.name.startswith('.env') or path.suffix in {'.log','.tmp','.pyc','.bak'}:continue
  if relative.parts[0] not in {'JustOneFarm','assets-source','docs','tests','tools','.github','README.md','README.de.md','LICENSE','CHANGELOG.md','.gitignore'}:continue
  write(z,path,path.relative_to(root.parent))
with zipfile.ZipFile(source) as z:assert z.testzip() is None
digest=hashlib.sha256(install.read_bytes()).hexdigest()
(out/f'{install.name}.sha256').write_text(f'{digest}  {install.name}\n')
manifest=[]
for path in [install,source,copy,out/f'JustOneFarm-v{version}-Bericht-2026-12-17.html']:
 if path.is_file():manifest.append({'file':path.name,'bytes':path.stat().st_size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
(out/f'JustOneFarm-v{version}-SHA256.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(json.dumps({'install_files':count,'artifacts':manifest},indent=2))
