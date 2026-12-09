# Controller Lab — Tutorials, manuals and support

Complete tutorials, full manuals and quick-start guides in **English, Português,
Español, Français, Deutsch, Italiano and 日本語**, with the editable sources used
to maintain them. Every language has its own full manual and quick-start in both
PDF and Markdown: **14 PDFs and 14 Markdown manuals**. The Markdown tutorials contain
the complete guide text from the same locale JSON used by the website, with local
images and downloads. MiSTer menu labels remain in English in every translation.

## Version covered

These documents describe **Controller Lab 1.1.3 in development**, pinned to
[`28bf508`](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/tree/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool). The verified public installation package
on **9 December 2026** remains **1.1.2**. The 1.1.3 source revision is not a
qualified public binary release. Each tutorial includes the menu-name mapping
for users of 1.1.2.

- [Public 1.1.2 release notes and installation packages](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)
- [Official binary distribution](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Controller Lab development branch](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/tree/controller-lab)
- [Exact source used for this documentation](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/tree/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool)

The repository's `main` branch also contains earlier LLAPI Tool implementation
material. Follow the pinned source links above when comparing this guide with
Controller Lab 1.1.3; publishing documentation does not update a MiSTer core.

## Tutorials and manuals in seven languages

| Language | Complete tutorial | Full manual | Quick-start | Connection overview |
| --- | --- | --- | --- | --- |
| English | [Read tutorial](Tutorial-en.md) | [PDF](manuals/Controller-Lab-Manual-en.pdf) · [Markdown](manuals/Controller-Lab-Manual-en.md) | [PDF](manuals/Controller-Lab-Quick-Start-en.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-en.md) | [PNG](assets/connections-en.png) · [SVG](assets/connections-en.svg) |
| Português | [Read tutorial](Tutorial-pt.md) | [PDF](manuals/Controller-Lab-Manual-pt.pdf) · [Markdown](manuals/Controller-Lab-Manual-pt.md) | [PDF](manuals/Controller-Lab-Quick-Start-pt.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-pt.md) | [PNG](assets/connections-pt.png) · [SVG](assets/connections-pt.svg) |
| Español | [Read tutorial](Tutorial-es.md) | [PDF](manuals/Controller-Lab-Manual-es.pdf) · [Markdown](manuals/Controller-Lab-Manual-es.md) | [PDF](manuals/Controller-Lab-Quick-Start-es.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-es.md) | [PNG](assets/connections-es.png) · [SVG](assets/connections-es.svg) |
| Français | [Read tutorial](Tutorial-fr.md) | [PDF](manuals/Controller-Lab-Manual-fr.pdf) · [Markdown](manuals/Controller-Lab-Manual-fr.md) | [PDF](manuals/Controller-Lab-Quick-Start-fr.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-fr.md) | [PNG](assets/connections-fr.png) · [SVG](assets/connections-fr.svg) |
| Deutsch | [Read tutorial](Tutorial-de.md) | [PDF](manuals/Controller-Lab-Manual-de.pdf) · [Markdown](manuals/Controller-Lab-Manual-de.md) | [PDF](manuals/Controller-Lab-Quick-Start-de.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-de.md) | [PNG](assets/connections-de.png) · [SVG](assets/connections-de.svg) |
| Italiano | [Read tutorial](Tutorial-it.md) | [PDF](manuals/Controller-Lab-Manual-it.pdf) · [Markdown](manuals/Controller-Lab-Manual-it.md) | [PDF](manuals/Controller-Lab-Quick-Start-it.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-it.md) | [PNG](assets/connections-it.png) · [SVG](assets/connections-it.svg) |
| 日本語 | [Read tutorial](Tutorial-ja.md) | [PDF](manuals/Controller-Lab-Manual-ja.pdf) · [Markdown](manuals/Controller-Lab-Manual-ja.md) | [PDF](manuals/Controller-Lab-Quick-Start-ja.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-ja.md) | [PNG](assets/connections-ja.png) · [SVG](assets/connections-ja.svg) |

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
| `menu.png` | Menu preview generated from the 1.1.3 menu definitions over simulated controller data; not a photograph of hardware. | [Pinned source](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/osd-main.png) |
| `dashboard.png` | Synthetic RTL simulation of the latest 1.1.3 revision: both LLAPI slots have valid reports and show the revised N64 drawing. This is a preview, not a physical MiSTer test. | [Pinned source](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/controller-lab-1.1.3-reconnected.png) |
| `unplug.png` | Simulated 1.1.3 waiting state: the old drawing disappears while P1 awaits a valid LLAPI report. | [Pinned source](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/controller-lab-1.1.3-insert-controller.png) |
| `n64.png` | Artwork preview generated from the 1.1.3 source: revised N64 on the left, unchanged Saturn Digital on the right. Not a photograph or a physical MiSTer capture. | [Pinned source](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/controller-art-n64.png) |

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
