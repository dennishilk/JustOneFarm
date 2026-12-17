#!/usr/bin/env python3
"""Validate public documentation, command coverage and release metadata."""
import pathlib,re
root=pathlib.Path(__file__).resolve().parents[1]
toc=(root/'JustOneFarm/JustOneFarm.toc').read_text()
version=re.search(r'^## Version: (.+)$',toc,re.M)[1]
interface=re.search(r'^## Interface: (.+)$',toc,re.M)[1]
assert version=='1.0.2' and interface=='16001'
assert 'Copyright (c) 2026 Dennis Hilk' in (root/'LICENSE').read_text()
missing=[]
for p in root.rglob('*.md'):
 if any(part in {'research','build','.git'} for part in p.relative_to(root).parts):continue
 for target in re.findall(r'\]\(([^\s)]+)\)',p.read_text()):
  if re.match(r'[a-zA-Z]+:',target) or target.startswith('#'):continue
  target=target.split('#',1)[0]
  if not (p.parent/target).exists():missing.append(f'{p.relative_to(root)}: {target}')
assert not missing,'Broken local links:\n'+'\n'.join(missing)
init=(root/'JustOneFarm/Core/Init.lua').read_text()
commands=set(re.findall(r'cmd=="([a-z]+)"',init))
tabs=re.search(r'local tabs=\{(.*?)\}',init)[1]
commands.update(re.findall(r'([a-z]+)=',tabs))
for name,other in [('README.md','README.de.md'),('README.de.md','README.md')]:
 s=(root/name).read_text()
 assert other in s and 'Farm smarter, not harder.' in s
 assert 'docs/assets/logo.webp' in s and (root/'docs/assets/logo.webp').is_file()
 assert 'JustOneFarm-v'+version+'.zip' in s and 'Interface-'+interface in s
 assert 'github/actions/workflow/status/' in s and 'style=flat-square' in s
 assert 'youtu.be/Fm_qXV0jZoM' in s
 for command in commands:
  assert re.search(r'/jof '+command+r'(?:\b|\s)',s),(name,command)
 for image in (root/'docs/screenshots').glob('*.png'):
  assert image.name in s,(name,image.name)
 for target in re.findall(r'(?:src|href)="([^"]+)"',s):
  if not re.match(r'[a-zA-Z]+:',target):assert (root/target).is_file(),target
assert len(list((root/'docs/screenshots').glob('*.png')))==9
print(f'REPOSITORY PASS: bilingual READMEs, {len(commands)} command tokens, nine real screenshots, local links, logo and release metadata.')
