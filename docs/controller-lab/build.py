#!/usr/bin/env python3
"""Build the self-contained preview and WordPress Custom HTML block."""
import base64
import html
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
LANGS = ['en', 'pt', 'es', 'fr', 'de', 'it', 'ja']
CSS = (ROOT / 'guide.css').read_text()
JS = (ROOT / 'guide.js').read_text()
ASSETS = json.loads((ROOT / 'assets.json').read_text())
MANUALS = json.loads((ROOT / 'manuals.json').read_text())

def esc(s):
    return html.escape(s, quote=True)

def image_urls(embedded):
    if not embedded and (ROOT / 'media.json').exists():
        return json.loads((ROOT / 'media.json').read_text())
    return {name:'data:image/png;base64,'+base64.b64encode((ROOT/'assets'/f'{name}.png').read_bytes()).decode() for name in ASSETS}

def render(embedded=False):
    data = {lang:json.loads((ROOT/f'{lang}.json').read_text()) for lang in LANGS}
    expected = set(data['en'])
    for lang,d in data.items():
        assert set(d)==expected, f'Incomplete translation: {lang}'
        for kind in ('full', 'quick'):
            assert MANUALS.get(f'{kind}_{lang}'), f'Missing {kind} manual for {lang}'
    urls=image_urls(embedded)
    result=['<div id="controller-lab-guide" lang="en">', '<div class="cl-toolbar"><a href="https://ultimatemister.com/tutorials/">← Tutorials &amp; Support</a><div class="cl-language-control"><label for="cl-language">Tutorial language</label><select id="cl-language" disabled>']
    for lang,d in data.items():
        result.append(f'<option value="{lang}" lang="{lang}">{esc(d["language_name"])}</option>')
    result.append('</select></div></div><p class="cl-status" role="status" aria-live="polite" aria-atomic="true"></p>')
    for lang,d in data.items():
        prefix=f'cl-{lang}-'
        def figure(name):
            asset_name=f'connections-{lang}' if name=='connections' else name
            dim=f'width="{ASSETS[asset_name]["width"]}" height="{ASSETS[asset_name]["height"]}"'
            return f'<figure><a href="{esc(urls[asset_name])}" target="_blank" rel="noopener"><img loading="lazy" decoding="async" src="{esc(urls[asset_name])}" {dim} alt="{esc(d[name+"_alt"])}"></a><figcaption>{d[name+"_caption"]}</figcaption></figure>'
        def section(name,title,content,cls=''):
            return f'<section class="cl-section {cls}" id="{prefix}{name}"><h2>{esc(title)}</h2>{content}</section>'
        def card(name, opened=False, tag=''):
            title=d[name+'_title']
            return '<details class="cl-card"'+(' open' if opened else '')+'><summary>'+((f'<span class="cl-connection-tag">{esc(tag)}</span> ') if tag else '')+esc(title)+'</summary><div class="cl-card-body">'+d[name+'_html']+'</div></details>'
        result.append(f'<details class="cl-language-panel" data-language="{lang}" data-language-label="{esc(d["language_label"])}" data-language-name="{esc(d["language_name"])}" data-page-title="{esc(d["page_title"])}" lang="{"pt-PT" if lang=="pt" else lang}"'+(' open' if lang=='en' else '')+f'><summary class="cl-language-summary">{esc(d["language_name"])}</summary><article id="{prefix}top">')
        nav=''.join(f'<a href="#{prefix}{key}">{esc(d[label])}</a>' for key,label in [('start','nav_start'),('connections','nav_connect'),('tests','nav_tests'),('help','nav_help')])
        result.append(f'<header class="cl-hero"><p class="cl-eyebrow">{esc(d["eyebrow"])}</p><h2>{esc(d["hero_title"])}</h2><p class="cl-hero-intro">{esc(d["intro"])}</p><nav class="cl-nav">{nav}</nav></header>')
        result.append('<div class="cl-version">'+d['version_note']+'</div>')
        result.append(section('changes',d['changes_title'],d['changes_html']+card('legacy')))
        result.append(section('start',d['start_title'],d['start_html']))
        connections='<p>'+esc(d['connections_intro'])+'</p>'+figure('connections')+'<div class="cl-connection-grid">'+''.join(card(key,False,tag) for key,tag in [('usb','USB'),('blisster','LLAPI · BLISSTER 2P'),('gpa','LLAPI · GPA ADV. 1P'),('snac','SNAC')])+'</div><div class="cl-note">'+d['shared_port_note']+'</div>'
        result.append(section('connections',d['connections_title'],connections))
        result.append(section('menu',d['menu_title'],figure('menu')+d['menu_html']))
        result.append(section('dashboard',d['dashboard_title'],d['dashboard_html']+figure('dashboard')+'<details class="cl-card cl-secondary"><summary>'+esc(d['unplug_title'])+'</summary><div class="cl-card-body">'+d['unplug_html']+figure('unplug')+'</div></details><details class="cl-card cl-secondary"><summary>'+esc(d['n64_title'])+'</summary><div class="cl-card-body">'+d['n64_html']+figure('n64')+'</div></details>'))
        result.append(section('tests',d['tests_title'],'<div class="cl-tests">'+''.join(card(key,key=='buttons') for key in ['buttons','analog','autofire','rumble'])+'</div>'))
        for key in ['advanced','firmware']:
            result.append(f'<section class="cl-section" id="{prefix}{key}"><details class="cl-card cl-secondary"><summary>{esc(d[key+"_title"])}</summary><div class="cl-card-body">{d[key+"_html"]}</div></details></section>')
        result.append(section('help',d['help_title'],d['help_html']))
        manual_links='<p>'+esc(d['manuals_intro'])+'</p><ul>'+''.join(f'<li><a href="{esc(MANUALS[url])}">{esc(d[label])}</a></li>' for url,label in [(f'full_{lang}','manual_full_label'),(f'quick_{lang}','manual_quick_label'),('github','github_manuals_label')])+'</ul>'
        result.append(section('manuals',d['manuals_title'],manual_links,'cl-resources'))
        result.append(section('resources',d['resources_title'],d['resources_html'],'cl-resources'))
        result.append(section('support',d['support_title'],d['support_html'],'cl-support'))
        result.append('<p class="cl-footnote">'+esc(d['footer'])+f'</p><a class="cl-back" href="#{prefix}top">'+esc(d['back_top'])+' ↑</a></article></details>')
    result.append('</div>')
    return '<style id="controller-lab-guide-css">\n'+CSS+'\n</style>\n'+''.join(result)+'\n<script id="controller-lab-guide-js">\n'+JS+'\n</script>'

def main():
    body=render(True)
    doc='<!doctype html><html lang="en" data-cl-standalone="yes"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Controller Lab — Tutorials &amp; Support</title><style>body{margin:0;background:#fff;color:#222229;font-family:system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}.cl-preview-wrap{max-width:1168px;margin:auto;padding:28px 24px}.cl-preview-brand{font-size:11px;letter-spacing:2px;color:#a91d5b;font-weight:750;margin:0 0 9px}.cl-preview-title{font-size:clamp(25px,3.8vw,40px);line-height:1.2;letter-spacing:-.6px;font-weight:750;margin:0 0 23px;padding-bottom:22px;border-bottom:1px solid #e3e3ea}@media(max-width:460px){.cl-preview-wrap{padding:20px 16px}.cl-preview-title{font-size:26px}}</style></head><body><main class="cl-preview-wrap"><p class="cl-preview-brand">ULTIMATE MISTER</p><h1 id="cl-document-title" class="cl-preview-title">Controller Lab — Tutorials &amp; Support</h1>'+body+'</main></body></html>'
    (ROOT/'Controller-Lab-Tutorials-and-Support.html').write_text(doc)
    (ROOT/'wordpress-block.html').write_text('<!-- wp:html -->\n'+render(False)+'\n<!-- /wp:html -->')
    print(json.dumps({'preview_bytes':len(doc.encode()),'wordpress_bytes':(ROOT/'wordpress-block.html').stat().st_size,'languages':LANGS}))

if __name__=='__main__':
    main()
