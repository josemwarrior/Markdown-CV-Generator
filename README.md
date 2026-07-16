# Markdown CV Generator

## What is

This repository contains a small Markdown-based CV generator.

CV content lives in `src/*.md`, the visual layout lives in `.template/template.tex`, and `make.sh` converts Markdown files into PDFs using Pandoc and Tectonic.

The repository includes a public example CV at `src/cv_dummy.md`. Personal CV files are intentionally ignored by Git, so you can use the project locally without accidentally committing private data.

Generated PDFs are written to `output/` and are also ignored by Git.

## Installation

Install the required tools:

```bash
brew install pandoc tectonic
```

On Linux, install Pandoc with your package manager and install Tectonic from your distribution, package manager, or the official installer.

You also need one of these hashing tools:

- `md5`, available by default on macOS
- `md5sum`, usually available by default on Linux

Make sure the script is executable:

```bash
chmod +x make.sh
```

## How to use

Run:

```bash
./make.sh
```

The script scans `src/*.md` and generates one PDF per Markdown file in `output/`.

On the first run, `make.sh` creates `.template/staged.csv`. This local file stores the last known hash for each Markdown CV. A PDF is generated only when:

- the Markdown file is not listed in `.template/staged.csv`
- the Markdown file has changed since the last successful generation

If a PDF is deleted but the Markdown file has not changed, the script will not regenerate it. To force regeneration, edit the Markdown file or remove its row from `.template/staged.csv`.

By default, Git tracks only the public example:

```text
src/cv_dummy.md
```

Your own CV files inside `src/` remain ignored unless you explicitly change `.gitignore`.

## Changing photo

Photos are referenced from each Markdown file using the `photo` field in the front matter:

```yaml
photo: "foto.example.png"
```

The image file must exist inside `.template/`.

The public dummy CV uses:

```yaml
photo: "foto.example.png"
```

For your private CVs, you can use your own local photo:

```yaml
photo: "foto.jpg"
```

Then place your real photo at:

```text
.template/foto.jpg
```

This file is ignored by Git, so you can keep your real photo locally without Git showing it as a file to commit.

You do not need to rename `foto.example.png`. Each CV chooses its own image through the `photo` field.
