#!/usr/bin/env python3
"""Export complete Controller Lab manuals and tutorials for GitHub.

Uses an explicit allowlist; website editor information, previews, temporary
outputs and archives are never copied. Run --check-inputs before publishing.
The exported copy supports --in-place to regenerate its Markdown mirrors.
"""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import shutil
import struct
import tempfile
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent
LANGS = ('en', 'pt', 'es', 'fr', 'de', 'it', 'ja')
SCREENSHOTS = ('menu', 'dashboard', 'unplug', 'n64')
SOURCE_REVISION = '28bf50853a9aae0611c938edeebf9d6e17409bf6'
DIST_REVISION = '5a8fc03785967d9b88554752eec709d12b3b12ea'
REPO = 'https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced'
DIST = 'https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer'
SOURCE_URL = f'{REPO}/tree/{SOURCE_REVISION}/Utilities/LLAPI-Tool'
RELEASE_URL = f'{DIST}/blob/{DIST_REVISION}/.github/releases/Controller-Lab-1.1.2-20261209.md'
MARKER = 'controller-lab-documentation-export-v1'
MANIFEST_NAME = 'MANIFEST.json'
MANUAL_OUTPUT_FILES = tuple(
    f'Controller-Lab-{kind}-{lang}.{extension}'
    for lang in LANGS
    for kind in ('Manual', 'Quick-Start')
    for extension in ('pdf', 'md')
)
MANUAL_FILES = (
    *MANUAL_OUTPUT_FILES,
    'build_japanese_manuals.py', 'build_manuals.py', 'manual_locales.json',
)
SOURCE_FILES = (
    *(f'{lang}.json' for lang in LANGS),
    'guide.css', 'guide.js', 'build.py', 'generate_connections.py',
    'export_github.py', 'assets.json', 'media.json', 'manuals.json',
)
UI_ONLY_KEYS = {'fallback_note'}


def digest(value: bytes) -> str:
    return hashlib.sha256(value).hexdigest()


class Fragment(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=False)
        self.structure = []
        self.links = []

    def handle_starttag(self, tag, attrs):
        self.structure.append(('start', tag, attrs))
        self.links.extend(value for key, value in attrs if key in ('href', 'src') and value)

    def handle_endtag(self, tag):
        self.structure.append(('end', tag))


def reject_private_material(path: str, data: bytes):
    if Path(path).suffix not in {'.json', '.md', '.py', '.css', '.js', '.svg'}:
        return
    value = data.decode('utf-8')
    for match in re.findall(r'https?://[^\s"\'<>]+', value):
        url = urlsplit(html.unescape(match))
        if '/wp-admin' in url.path or re.search(r'(?:^|&)preview(?:=|_|&|$)', url.query, re.I):
            raise ValueError(f'Private editor/preview URL in {path}')
        if 'chatgpt.com/library' in (url.netloc + url.path):
            raise ValueError(f'Private saved-file URL in {path}')
    if re.search(r'libfile[_-][a-zA-Z0-9][a-zA-Z0-9_-]{12,}', value):
        raise ValueError(f'Private saved-file identifier in {path}')
    if '/workspace/' + 'scratch/' in value:
        raise ValueError(f'Temporary workspace path in {path}')


def load_inputs(source: Path):
    paths = list(SOURCE_FILES)
    paths.extend(f'assets/{name}.png' for name in SCREENSHOTS)
    paths.extend(f'assets/connections-{lang}.png' for lang in LANGS)
    paths.extend(f'manuals/{name}' for name in MANUAL_FILES)
    paths.append('assets/connections-manifest.json')
    paths.extend(f'assets/connections-{lang}.svg' for lang in LANGS
                 if (source / f'assets/connections-{lang}.svg').is_file())
    missing = [name for name in paths if not (source / name).is_file()]
    if missing:
        raise ValueError('Required publication inputs are not ready: ' + ', '.join(missing))
    files = {name: (source / name).read_bytes() for name in paths}
    for name, value in files.items():
        reject_private_material(name, value)
    locales = {lang: json.loads(files[f'{lang}.json']) for lang in LANGS}
    baseline = locales['en']
    for lang, data in locales.items():
        if list(data) != list(baseline):
            raise ValueError(f'Locale keys/order differ: {lang}')
        for key, value in data.items():
            if not isinstance(value, str) or not value:
                raise ValueError(f'Empty/non-text locale field: {lang}.{key}')
            original = baseline[key]
            a, b = Fragment(), Fragment()
            a.feed(original)
            b.feed(value)
            if a.structure != b.structure:
                raise ValueError(f'HTML structure differs: {lang}.{key}')
            for tag in ('code', 'kbd'):
                pattern = rf'<{tag}>(.*?)</{tag}>'
                if re.findall(pattern, original) != re.findall(pattern, value):
                    raise ValueError(f'Protected {tag} differs: {lang}.{key}')
            if a.links != b.links:
                raise ValueError(f'HTML URLs differ: {lang}.{key}')
    assets = json.loads(files['assets.json'])
    media = json.loads(files['media.json'])
    manuals = json.loads(files['manuals.json'])
    for lang in LANGS:
        for key, title in (('full', 'Manual'), ('quick', 'Quick-Start')):
            name = f'{key}_{lang}'
            url = manuals.get(name)
            if not isinstance(url, str):
                raise ValueError(f'Manual download configuration missing {name}')
            parsed = urlsplit(url)
            filename = Path(unquote(parsed.path)).name
            # WordPress may append an upload number; reviewed revisions may use
            # a dated suffix. Keep the document/language stem exact while
            # permitting a safe ASCII suffix, never another path or extension.
            expected = rf'Controller-Lab-{title}-{lang}(?:-[A-Za-z0-9]+(?:[-_][A-Za-z0-9]+)*)?\.pdf'
            if (parsed.scheme != 'https'
                    or parsed.netloc not in ('ultimatemister.com', 'www.ultimatemister.com')
                    or not re.fullmatch(expected, filename)):
                raise ValueError(f'Manual download points to the wrong language/document: {name}')
    github = urlsplit(manuals.get('github', ''))
    if github.scheme != 'https' or github.netloc != 'github.com':
        raise ValueError('Public GitHub manual index is missing from manuals.json')
    for name in (*SCREENSHOTS, *(f'connections-{lang}' for lang in LANGS)):
        if name not in assets or name not in media:
            raise ValueError(f'Asset/media configuration missing {name}')
        data = files[f'assets/{name}.png']
        if not data.startswith(b'\x89PNG\r\n\x1a\n'):
            raise ValueError(f'Not a PNG: {name}')
        width, height = struct.unpack('>II', data[16:24])
        if (width, height) != (assets[name]['width'], assets[name]['height']):
            raise ValueError(f'PNG dimensions differ from assets.json: {name}')
        if assets[name].get('sha256') and digest(data) != assets[name]['sha256']:
            raise ValueError(f'PNG hash differs from assets.json: {name}')
    connections = json.loads(files['assets/connections-manifest.json'])
    for entry in connections['assets']:
        png = f'assets/{entry["png"]}'
        if png in files and digest(files[png]) != entry['png_sha256']:
            raise ValueError(f'Connection PNG hash mismatch: {png}')
        svg = f'assets/{entry["svg"]}'
        if svg in files and digest(files[svg]) != entry['svg_sha256']:
            raise ValueError(f'Connection SVG hash mismatch: {svg}')
    for name in MANUAL_OUTPUT_FILES:
        if name.endswith('.pdf'):
            value = files[f'manuals/{name}']
            if not value.startswith(b'%PDF-') or b'%%EOF' not in value[-2048:]:
                raise ValueError(f'Incomplete PDF: {name}')
        elif not files[f'manuals/{name}'].strip():
            raise ValueError(f'Empty Markdown manual: {name}')
    return files, locales, assets


def github_heading(text: str) -> str:
    text = re.sub(r'<[^>]+>', '', html.unescape(text)).lower()
    text = re.sub(r'[^\w\-\s]', '', text)
    return re.sub(r'\s', '-', text)


def markdown_label(text: str) -> str:
    return text.replace('\\', '\\\\').replace('[', '\\[').replace(']', '\\]')


def tutorial(lang: str, locales: dict) -> str:
    data = locales[lang]
    used = set()
    output = []

    def value(key):
        used.add(key)
        return data[key]

    def put(text):
        output.append(text.strip())

    def heading(key, level=2):
        put('#' * level + ' ' + value(key))

    def body(key):
        # Original complete HTML is intentionally retained: GitHub renders it,
        # preserving menu literals, tables, links and all technical caveats.
        put(value(key))

    def section(name, level=2):
        heading(name + '_title', level)
        body(name + '_html')

    def figure(name):
        image_name = f'connections-{lang}' if name == 'connections' else name
        put(f'![{markdown_label(value(name + "_alt"))}](assets/{image_name}.png)')
        put('*' + value(name + '_caption') + '*')

    heading('page_title', 1)
    current_language = value('language_name')
    lang_links = ' · '.join(
        f'**{current_language}**' if code == lang else
        f'[{locales[code]["language_name"]}](Tutorial-{code}.md)'
        for code in LANGS)
    put(value('language_label') + ': ' + lang_links)
    put('**' + value('eyebrow') + '**')
    heading('hero_title')
    body('intro')
    nav = []
    for name in ('start', 'connect', 'tests', 'help'):
        target = 'connections_title' if name == 'connect' else name + '_title'
        nav.append(f'[{value("nav_" + name)}](#{github_heading(data[target])})')
    put(' · '.join(nav))
    body('version_note')
    section('changes')
    section('legacy', 3)
    section('start')
    heading('connections_title')
    body('connections_intro')
    figure('connections')
    for name in ('usb', 'blisster', 'gpa', 'snac'):
        section(name, 3)
    body('shared_port_note')
    heading('menu_title')
    figure('menu')
    body('menu_html')
    heading('dashboard_title')
    body('dashboard_html')
    figure('dashboard')
    for name in ('unplug', 'n64'):
        section(name, 3)
        figure(name)
    heading('tests_title')
    for name in ('buttons', 'analog', 'autofire', 'rumble'):
        section(name, 3)
    for name in ('advanced', 'firmware', 'help'):
        section(name)
    heading('manuals_title')
    body('manuals_intro')
    put('\n'.join((
        f'- [{value("manual_full_label")}](manuals/Controller-Lab-Manual-{lang}.pdf) · [Markdown](manuals/Controller-Lab-Manual-{lang}.md)',
        f'- [{value("manual_quick_label")}](manuals/Controller-Lab-Quick-Start-{lang}.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-{lang}.md)',
        f'- [{value("github_manuals_label")}](README.md)',
    )))
    section('resources')
    section('support')
    body('footer')
    put(f'[{value("back_top")}](#{github_heading(data["page_title"])})')
    unhandled = set(data) - used - UI_ONLY_KEYS
    if unhandled:
        raise ValueError(f'Unrendered tutorial fields in {lang}: {sorted(unhandled)}')
    result = '\n\n'.join(output) + '\n'
    for key, text in data.items():
        if key.endswith('_html') and text not in result:
            raise ValueError(f'Guide section not preserved verbatim: {lang}.{key}')
    return result


def public_readme(locales: dict, assets: dict) -> str:
    language_rows = '\n'.join(
        f'| {locales[lang]["language_name"]} | [Read tutorial](Tutorial-{lang}.md) | '
        f'[PDF](manuals/Controller-Lab-Manual-{lang}.pdf) · '
        f'[Markdown](manuals/Controller-Lab-Manual-{lang}.md) | '
        f'[PDF](manuals/Controller-Lab-Quick-Start-{lang}.pdf) · '
        f'[Markdown](manuals/Controller-Lab-Quick-Start-{lang}.md) | '
        f'[PNG](assets/connections-{lang}.png) · [SVG](assets/connections-{lang}.svg) |'
        for lang in LANGS)
    # The source screenshots have upstream evidence. Newly drawn connection
    # overviews have their own editable SVG files and generator.
    provenance_rows = '\n'.join(
        f'| `{name}.png` | {locales["en"][name + "_caption"]} | '
        f'[Pinned source]({assets[name]["source_url"]}) |'
        for name in SCREENSHOTS)
    return f'''# Controller Lab — Tutorials, manuals and support

Complete tutorials, full manuals and quick-start guides in **English, Português,
Español, Français, Deutsch, Italiano and 日本語**, with the editable sources used
to maintain them. Every language has its own full manual and quick-start in both
PDF and Markdown: **14 PDFs and 14 Markdown manuals**. The Markdown tutorials contain
the complete guide text from the same locale JSON used by the website, with local
images and downloads. MiSTer menu labels remain in English in every translation.

## Version covered

These documents describe **Controller Lab 1.1.3 in development**, pinned to
[`{SOURCE_REVISION[:7]}`]({SOURCE_URL}). The verified public installation package
on **9 December 2026** remains **1.1.2**. The 1.1.3 source revision is not a
qualified public binary release. Each tutorial includes the menu-name mapping
for users of 1.1.2.

- [Public 1.1.2 release notes and installation packages]({RELEASE_URL})
- [Official binary distribution]({DIST})
- [Controller Lab development branch]({REPO}/tree/controller-lab)
- [Exact source used for this documentation]({SOURCE_URL})

The repository's `main` branch also contains earlier LLAPI Tool implementation
material. Follow the pinned source links above when comparing this guide with
Controller Lab 1.1.3; publishing documentation does not update a MiSTer core.

## Tutorials and manuals in seven languages

| Language | Complete tutorial | Full manual | Quick-start | Connection overview |
| --- | --- | --- | --- | --- |
{language_rows}

Each tutorial covers installation, version differences, USB, BlisSTer LLAPI,
GPA Advanced LLAPI, native SNAC, menu navigation, report interpretation, controller
illustrations, buttons, analog calibration, autofire, rumble, firmware package
checks, troubleshooting and support details.

Choose the full manual for detailed explanations or the quick-start for the
initial connection and setup steps. These are the same language-specific manual
files linked from the website tutorial. The PDFs are documents, not firmware or
SD-card installation packages.

## Images and provenance

The four core images are source-derived previews or RTL simulations. They use
synthetic data and are **not photographs or captures of physical hardware tests**.
Their file hashes, dimensions and source revision are recorded in [assets.json](assets.json).

| Image | Meaning | Source |
| --- | --- | --- |
{provenance_rows}

The seven connection overviews are exact logical diagrams with localized text.
They distinguish ordinary MiSTer USB from the shared USER I/O interface: LLAPI
and SNAC are alternatives there, and USB can be selected independently per player.
They do not specify physical pinouts or power wiring. Editable SVG counterparts,
the [generator](generate_connections.py) and the
[connection asset manifest](assets/connections-manifest.json) are included.

## Maintained files

- `Tutorial-en.md`, `Tutorial-pt.md`, `Tutorial-es.md`, `Tutorial-fr.md`,
  `Tutorial-de.md`, `Tutorial-it.md`, `Tutorial-ja.md`: generated GitHub mirrors.
- `en.json`, `pt.json`, `es.json`, `fr.json`, `de.json`, `it.json`, `ja.json`:
  the complete translated source text.
- `guide.css`, `guide.js`, `build.py`: website layout, language selection and HTML generation.
- `assets.json`, `media.json`, `manuals.json`: local asset provenance and public website/download links.
- `assets/`: the four core images, seven connection PNGs, their editable SVGs and the diagram manifest.
- `manuals/`: the full manual and quick-start in PDF and Markdown for all seven languages.
- `manuals/build_manuals.py`, `manuals/manual_locales.json`: the six additional
  language editions and their localized quick-start/source text.
- `manuals/build_japanese_manuals.py`: the original Japanese document generator.
- `generate_connections.py`: recreates the seven localized logical diagrams.
- `export_github.py`: validates and regenerates these GitHub tutorial mirrors and index.
- `MANIFEST.json`: byte counts and SHA-256 hashes of the exported public files.

The sources are deliberately kept beside `assets/` and `manuals/` so all generators
retain their relative paths. Standalone HTML previews, old archives, local logs
and private website administration information are not part of this publication.

## Regenerate the documents

Run commands from this directory. Regenerating the Markdown and website HTML
requires Python 3 and only its standard library:

```bash
python3 export_github.py --in-place
python3 build.py
```

The first command validates locale parity, protected menu/code literals, complete
sections, local references and the publication inputs before writing the Markdown.
It uses the already generated diagram and manual files. The second command writes
a standalone HTML preview and a WordPress HTML block; both are generated outputs
excluded by this directory's `.gitignore`.

To regenerate diagrams and PDFs, install Pillow, PyMuPDF, fontTools and lxml,
plus the Noto Sans and Noto Sans CJK JP regular/bold fonts expected by the scripts.
On Debian/Ubuntu the font packages are `fonts-noto-core` and
`fonts-noto-cjk`. A virtual environment can hold the Python dependencies:

```bash
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install Pillow PyMuPDF fonttools lxml
python3 generate_connections.py
python3 manuals/build_manuals.py
python3 export_github.py --in-place
python3 build.py
```

`build_manuals.py` generates the six additional language pairs: English,
Portuguese, Spanish, French, German and Italian. The existing Japanese pair is
built with the original generator, `manuals/build_japanese_manuals.py`. To
regenerate a subset of the six additional editions, pass comma-separated
language codes, for example `python3 manuals/build_manuals.py --languages en,pt`.
For Japanese, use `python3 manuals/build_japanese_manuals.py` and review its
output separately before export.

Font files are referenced by the paths declared in the generators; they are not
bundled. Inspect PDF page layout and diagram text after changing content or fonts.
If diagram files change, update their dimensions/hashes in `assets.json` and any
new public image URLs in `media.json` before the final export. Keep the same keys
across languages and preserve the English MiSTer menu labels, code, keys and
source URLs. The language-selector fallback text is specific to the HTML page;
the Markdown mirrors instead link directly to the seven language files.

## Support

Use [Ultimate MiSTer support](https://ultimatemister.com/contact-us/) with the core
version, input type, adapter, controller, cable, selected player input and a photo
of the complete screen. The tutorials explain the additional details useful for
LLAPI mapping reports.
'''


def root_readme_section() -> str:
    return f'''## Controller Lab manuals and tutorials

[Open the Controller Lab documentation](docs/controller-lab/README.md) for the
complete tutorial in **English, Português, Español, Français, Deutsch, Italiano
and 日本語**, localized connection diagrams, and a **full manual and quick-start
in PDF and Markdown for each of the seven languages**. All **14 PDFs and
14 Markdown manuals**, editable translations, diagrams and document generators
are included.

These manuals cover [Controller Lab 1.1.3 development source]({SOURCE_URL}).
The verified public installation package remains [1.1.2]({RELEASE_URL}); each
tutorial includes its earlier menu names. The current Controller Lab development
source is maintained on [the controller-lab branch]({REPO}/tree/controller-lab).
Documentation publication does not promote a development build to a public release.
'''


def local_references(name: str, text: str):
    parser = Fragment()
    parser.feed(text)
    targets = list(parser.links)
    targets.extend(re.findall(r'!?\[[^\]\n]+\]\(([^\s)]+)\)', text))
    for target in targets:
        parsed = urlsplit(html.unescape(target).strip('<>'))
        if parsed.scheme or parsed.netloc or not parsed.path:
            continue
        yield (Path(name).parent / unquote(parsed.path)).as_posix()


def create_files(inputs: dict, locales: dict, assets: dict) -> dict:
    output = dict(inputs)
    for lang in LANGS:
        output[f'Tutorial-{lang}.md'] = tutorial(lang, locales).encode('utf-8')
    output['README.md'] = public_readme(locales, assets).encode('utf-8')
    output['.gitignore'] = (
        '/.venv/\n/tmp/\n__pycache__/\n*.pyc\n/*.html\n/*.zip\n/*.log\n/validation.json\n'
    ).encode()
    for name, value in output.items():
        reject_private_material(name, value)
        if name.endswith('.md'):
            for target in local_references(name, value.decode('utf-8')):
                # Resolve .. without requiring a staged filesystem.
                parts = []
                for part in Path(target).parts:
                    if part == '..':
                        if not parts:
                            raise ValueError(f'Local link leaves documentation: {name}: {target}')
                        parts.pop()
                    elif part != '.':
                        parts.append(part)
                normalized = '/'.join(parts)
                if normalized not in output:
                    raise ValueError(f'Missing local reference: {name}: {target}')
    manifest = {
        'format': MARKER,
        'source_revision': SOURCE_REVISION,
        'public_installation_package': '1.1.2',
        'languages': list(LANGS),
        'manual_languages': list(LANGS),
        'manual_pdf_files': sum(name.endswith('.pdf') for name in MANUAL_OUTPUT_FILES),
        'manual_markdown_files': sum(name.endswith('.md') for name in MANUAL_OUTPUT_FILES),
        'locale_fields': len(locales['en']),
        'files': {name: {'bytes': len(value), 'sha256': digest(value)}
                  for name, value in sorted(output.items())},
    }
    output[MANIFEST_NAME] = (json.dumps(manifest, ensure_ascii=False, indent=2) + '\n').encode()
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=ROOT)
    parser.add_argument('--destination', type=Path,
                        help='Documentation directory to create; defaults to a sibling staging tree')
    parser.add_argument('--in-place', action='store_true',
                        help='Regenerate Markdown and index in an existing public documentation tree')
    parser.add_argument('--check-inputs', action='store_true',
                        help='Validate complete inputs and proposed output without writing files')
    args = parser.parse_args()
    source = args.source.resolve()
    if args.in_place and args.destination:
        parser.error('--in-place and --destination are mutually exclusive')
    destination = source if args.in_place else (
        args.destination or source.parent / 'controller-lab-github-export' / 'docs' / 'controller-lab'
    ).resolve()
    if destination == source and not args.in_place:
        parser.error('Use --in-place when source and destination are the same')
    try:
        inputs, locales, assets = load_inputs(source)
        output = create_files(inputs, locales, assets)
        # Detect a concurrent edit before publishing a mixed source snapshot.
        changed = [name for name, value in inputs.items()
                   if (source / name).read_bytes() != value]
        if changed:
            raise ValueError('Inputs changed during export: ' + ', '.join(changed))
        if args.check_inputs:
            print(json.dumps({'ready': True, 'languages': len(LANGS),
                              'locale_fields': len(locales['en']), 'files': len(output),
                              'manual_pdfs': sum(name.endswith('.pdf') for name in MANUAL_OUTPUT_FILES),
                              'manual_markdown': sum(name.endswith('.md') for name in MANUAL_OUTPUT_FILES),
                              'bytes': sum(map(len, output.values()))}))
            return
        if args.in_place:
            for name, value in output.items():
                # Existing source/asset files are preserved byte for byte.
                if name in inputs:
                    continue
                (destination / name).write_bytes(value)
        else:
            if destination.exists():
                marker_path = destination / MANIFEST_NAME
                if not marker_path.is_file() or json.loads(marker_path.read_text()).get('format') != MARKER:
                    raise ValueError('Destination is not a previous generated export; choose an empty path')
            destination.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.TemporaryDirectory(prefix='.controller-lab-export-', dir=destination.parent) as temp:
                staged = Path(temp) / 'controller-lab'
                for name, value in output.items():
                    target = staged / name
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(value)
                if destination.exists():
                    shutil.rmtree(destination)
                staged.rename(destination)
            proposed = destination.parent.parent / 'Controller-Lab-README-Section.md'
            proposed.write_text(root_readme_section(), encoding='utf-8')
        print(json.dumps({'destination': str(destination), 'languages': len(LANGS),
                          'locale_fields': len(locales['en']), 'files': len(output),
                          'bytes': sum(map(len, output.values())),
                          'manuals': [name for name in MANUAL_FILES if name.endswith(('.md', '.pdf'))]}))
    except (ValueError, KeyError, OSError, json.JSONDecodeError) as error:
        parser.exit(1, f'Export stopped: {error}\n')


if __name__ == '__main__':
    main()
