#!/usr/bin/env python3
import pathlib,re,struct
root=pathlib.Path(__file__).resolve().parents[1]
addon=root/'JustOneFarm'
files=list(addon.rglob('*.lua'))
entries=[line.strip().replace('\\','/') for line in (addon/'JustOneFarm.toc').read_text().splitlines() if line.strip().endswith('.lua')]
assert len(entries)==len(set(entries))
assert set(entries)=={p.relative_to(addon).as_posix() for p in files}
for entry in entries: assert (addon/entry).is_file() and '..' not in entry
code='\n'.join(p.read_text() for p in files)
for forbidden in ['CombatLogGetCurrentEventInfo','COMBAT_LOG_EVENT_UNFILTERED','SendChatMessage','SendAddonMessage','RunMacroText','CastSpellByName','DisenchantItem','BuyAuction','PostItem','CancelAuction','loadstring','io.open','os.execute','EquipItemByName','EquipCursorItem','AutoEquipCursorItem','PickupInventoryItem','RepairAllItems(','C_HTTP','socket.http','http.request']:
 assert forbidden not in code,forbidden
assert 'ResetAllCombatSessions' not in code
for glyph in ['↑','↓','✓','◢']:
 assert glyph not in code,glyph
assert '## Interface: 16001' in (addon/'JustOneFarm.toc').read_text()
version=re.search(r'^## Version: (\d+\.\d+\.\d+)$',(addon/'JustOneFarm.toc').read_text(),re.M)[1]
assert 'C_AddOns.GetAddOnMetadata' in (addon/'Core/Bootstrap.lua').read_text()
assert version not in code,'Runtime version must be sourced from TOC, not duplicated in Lua'
assert '## Title: Just One Farm' in (addon/'JustOneFarm.toc').read_text()
assert '## SavedVariables: JustOneFarmDB' in (addon/'JustOneFarm.toc').read_text()
portrait=addon/'Assets/DeveloperAvatar.tga'
data=portrait.read_bytes();width,height=struct.unpack_from('<HH',data,12)
assert data[2]==2 and data[16]==24 and width==height==256
assert len(data)>=18+width*height*3
assert 'Assets\\\\DeveloperAvatar.tga' in (addon/'UI/About.lua').read_text()
assert not list(addon.rglob('*DeveloperPortrait*'))
assert 'Copyright (c) 2026 APGM82' in (addon/'Licenses/DisenchantForever-MIT.txt').read_text()
print(f'STATIC PASS: {len(files)} Lua files, exact TOC load set, no prohibited calls; metadata version {version}/target checked.')
print('Original avatar: 256 × 256 uncompressed 24-bit TGA; native path and third-party MIT notice present.')
print('Static scan is not Blizzard approval or a live taint/performance test.')
