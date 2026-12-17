#!/usr/bin/env python3
"""Build a self-contained, offline-readable release review, not an in-game screenshot."""
import base64,html,io,pathlib,re
from PIL import Image
root=pathlib.Path(__file__).resolve().parents[1]
out=root.parent/'deliverables';out.mkdir(exist_ok=True)
version=re.search(r'^## Version: (.+)$',(root/'JustOneFarm/JustOneFarm.toc').read_text(),re.M)[1]
test_count=int(re.search(r'RESULT (\d+) passed; 0 failed',(root/'tests/latest-output.txt').read_text())[1])
def esc(s):return html.escape(s,quote=True)
def inline(text):
    text=esc(text)
    text=re.sub(r'\[([^]]+)\]\((https://[^)]+)\)',lambda m:f'<a href="{m[2]}">{m[1]}</a>',text)
    text=re.sub(r'`([^`]+)`',r'<code>\1</code>',text)
    return re.sub(r'\*\*([^*]+)\*\*',r'<strong>\1</strong>',text)
def md(text):
    lines=text.splitlines();result=[];i=0
    while i<len(lines):
        line=lines[i]
        if not line.strip():i+=1;continue
        if line.startswith('```'):
            i+=1;block=[]
            while i<len(lines) and not lines[i].startswith('```'):block.append(lines[i]);i+=1
            result.append('<pre>'+esc('\n'.join(block))+'</pre>');i+=1;continue
        if line.startswith('|'):
            rows=[]
            while i<len(lines) and lines[i].startswith('|'):
                row=[c.strip() for c in lines[i].strip().strip('|').split('|')]
                if not all(re.fullmatch(r':?-+:?',c.replace(' ','')) for c in row):rows.append(row)
                i+=1
            result.append('<div class="table"><table>')
            for n,row in enumerate(rows):
                tag='th' if n==0 else 'td';result.append('<tr>'+''.join(f'<{tag}>'+inline(c)+f'</{tag}>' for c in row)+'</tr>')
            result.append('</table></div>');continue
        heading=re.match(r'^(#{1,6}) (.*)',line)
        if heading:
            level=min(6,len(heading[1])+1);result.append(f'<h{level}>'+inline(heading[2])+f'</h{level}>');i+=1;continue
        if line.startswith('- ') or re.match(r'^\d+\. ',line):
            ordered=bool(re.match(r'^\d+\. ',line));tag='ol' if ordered else 'ul';result.append(f'<{tag}>')
            while i<len(lines) and (bool(re.match(r'^\d+\. ',lines[i])) if ordered else lines[i].startswith('- ')):
                result.append('<li>'+inline(re.sub(r'^\d+\. |^- ','',lines[i]))+'</li>');i+=1
            result.append(f'</{tag}>');continue
        paragraph=[line];i+=1
        while i<len(lines) and lines[i].strip() and not lines[i].startswith(('#','|','```','- ')) and not re.match(r'^\d+\. ',lines[i]):paragraph.append(lines[i]);i+=1
        result.append('<p>'+inline(' '.join(paragraph))+'</p>')
    return '\n'.join(result)
image=io.BytesIO();Image.open(root/'JustOneFarm/Assets/DeveloperAvatar.tga').save(image,format='PNG')
portrait=base64.b64encode(image.getvalue()).decode()
sections=[('source-notes','Tooltip-Hinweise in den Entzauberungstab verschoben','HOTFIX-1.0.2.md'),('hotfix','Kompakte Tooltips · aktuelle Änderung','HOTFIX-1.0.1.md'),('changes','Umsetzung, Fehler und Dateien','RELEASE-1.0.0.md'),('sources','Preisquellen und geprüfte APIs','PRICE-SOURCES.md'),('licenses','Entzauberungsquellen und Lizenzen','DISENCHANT-SOURCES.md'),('de','Entzauberungsdaten und optionaler Import','DISENCHANT-DATA.md'),('test','Tests und Nachweisgrenzen','TEST-REPORT.md'),('client','Dennis’ abschließender Ingame-Test','RELEASE-ABNAHME.de.md'),('cfde','CurseForge-Text · Deutsch','CURSEFORGE.de.md'),('cfen','CurseForge-Text · Englisch','CURSEFORGE.en.md'),('publish','Veröffentlichungsfelder und Screenshots','CURSEFORGE-PUBLISH.md'),('release','Kurzer Release-Text','RELEASE-NOTES.de.md')]
content=[]
for ident,title,file in sections:content.append(f'<details id="{ident}"'+(' open' if ident=='changes' else '')+'><summary>'+title+'</summary><div class="body">'+md((root/'docs'/file).read_text())+'</div></details>')
files=(root/'docs/CHANGED-FILES.txt').read_text();content.append('<details><summary>Vollständige Dateiliste</summary><pre>'+esc(files)+'</pre></details>')
for file in ['latest-output.txt','lua51-output.txt','install-lua54-output.txt','install-lua51-output.txt']:
    log=(root/'tests'/file).read_text();assert f'{test_count} passed; 0 failed' in log
    content.append('<details><summary>'+esc(file)+'</summary><pre>'+esc(log)+'</pre></details>')
style='''*{box-sizing:border-box}body{margin:0;background:#121313;color:#dedbd4;font:16px/1.65 system-ui,sans-serif}a{color:#e1ba7e}header{background:radial-gradient(ellipse at 85% 10%,#4b2723,#201c1a 65%);border-bottom:1px solid #6b5033;padding:48px max(24px,6vw)}.hero{max-width:1120px;margin:auto;display:grid;grid-template-columns:1fr 190px;gap:40px;align-items:center}h1{font:clamp(36px,6vw,65px)/1.1 Georgia,serif;color:#e5c694;margin:12px 0}.eyebrow{font-size:12px;letter-spacing:2px;text-transform:uppercase;color:#bda888}.tag{display:inline-block;background:#422923;color:#e6baa5;border:1px solid #81583f;padding:4px 12px;border-radius:20px;font-size:12px}.portrait{width:190px;border:1px solid #9a7646;padding:5px;background:#1a1715}.caption{font-size:11px;color:#b8a790}.wrap{max-width:1180px;margin:auto;padding:30px 24px 70px}.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:16px}.card{background:#211e1a;border:1px solid #4e4232;padding:20px}.card strong{display:block;color:#e1bd83;font:24px Georgia,serif}.card p{font-size:14px;color:#bcb6ac}.notice{border-left:3px solid #b67a49;background:#2c221b;padding:18px 22px;margin:26px 0}nav{display:flex;flex-wrap:wrap;gap:12px;margin:26px 0}nav a{font-size:13px;border:1px solid #5b4935;padding:6px 12px;text-decoration:none}details{border:1px solid #443e34;background:#1b1b19;margin:14px 0;scroll-margin-top:16px}summary{cursor:pointer;padding:18px 22px;color:#e1c18b}.body{padding:0 24px 24px}h2,h3,h4{color:#d8b67e;line-height:1.35}h2{font-size:24px}h3{font-size:21px}.table{overflow:auto}table{border-collapse:collapse;font-size:13px;width:100%}td,th{padding:10px 12px;border:1px solid #484035;vertical-align:top;text-align:left}th{background:#2b2720}code{color:#e0c3a0;background:#302b24;padding:1px 5px;overflow-wrap:anywhere}pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#151513;padding:18px;font:12px/1.7 monospace;color:#c9c4b8}li{margin:8px 0}footer{margin-top:32px;color:#aaa08e;font-size:13px}@media(max-width:720px){.hero{grid-template-columns:1fr}.portrait{width:190px}.cards{grid-template-columns:1fr}header{padding:30px 22px}.body{padding:0 15px 20px}}@media print{body,details{background:white;color:#111}header{background:#eee}.wrap{max-width:none}nav{display:none}code,pre{color:#111;background:#eee}summary,h1,h2,h3{color:#222}}'''
navigation=''.join(f'<a href="#{ident}">{title}</a>' for ident,title,_ in sections)
page=f'''<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Just One Farm · Release {version} · Entwicklungsbericht</title><style>{style}</style><body><header><div class="hero"><div><div class="eyebrow">Dennis Hilk (nebu) · WoW Forever · 17. Dezember 2026</div><h1>Just One Farm</h1><p>Farm smarter, not harder.</p><span class="tag">{version} · für den Ingame-Test vorbereitet</span><p>Itemtooltips mit Preisen und möglichen Entzauberungsmaterialien. Referenz- und Schätzungshinweise stehen im Entzauberungstab.</p><p><a href="https://www.dennishilk.com">Website</a> · <a href="https://github.com/dennishilk">GitHub</a> · <a href="https://www.youtube.com/@dennishilk">YouTube</a><br>WoW EU Normal PvE – Dennis Hilk · Horde</p></div><div><img class="portrait" alt="Dennis’ Originalavatar: Glatze, Vollbart, Linux-T-Shirt und I use Arch btw" src="data:image/png;base64,{portrait}"><div class="caption">Dennis’ Originalavatar · vollständiges Motiv, nur proportional konvertiert. Native Darstellung für die abschließende Abnahme vorbereitet.</div></div></div></header><main class="wrap"><div class="cards"><div class="card"><strong>{test_count} Mocktests</strong><p>Bestanden unter Lua 5.1 und 5.4, auch gegen die entpackten Installationsdateien.</p></div><div class="card"><strong>Lokal gespeichert</strong><p>Keine Telemetrie oder externen Netzwerkanfragen. Preisgetter starten keinen Scan.</p></div><div class="card"><strong>Freigabe durch Dennis</strong><p>Classic-Referenz als Schätzung. Neue Änderungen werden abschließend im Forever-Client geprüft.</p></div></div><div class="notice"><strong>Stand:</strong> Auf dem gespeicherten Alpha-3-Stand fortgesetzt, Schema 2 und bisherige Funktionen erhalten. Installations- und Quellpaket sind vorbereitet. Nichts wurde auf GitHub oder CurseForge veröffentlicht.</div><nav>{navigation}</nav>{''.join(content)}<footer>Just One Farm · entwickelt von Dennis Hilk (nebu) · MIT-Code.<br>Diese eigenständige HTML-Datei lädt keine externen Skripte, Fonts oder Bilder. Enthält Umsetzung, vollständige Dateiliste, Release-Texte, Quellen und Testausgaben.</footer></main><script>document.querySelectorAll('nav a').forEach(a=>a.addEventListener('click',()=>{{document.querySelector(a.getAttribute('href')).open=true;}}));window.addEventListener('beforeprint',()=>document.querySelectorAll('details').forEach(d=>d.open=true));</script></body></html>'''
destination=out/f'JustOneFarm-v{version}-Bericht-2026-12-17.html';destination.write_text(page)
print('Created',destination.name,len(page.encode()),'bytes')
