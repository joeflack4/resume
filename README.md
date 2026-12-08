# Personal résumeé and associated builder

## Set up
- Install pandoc (MacOS, can do: `brew install pandoc`)

### Windows
1. Install pandoc and make:
   ```
   winget install --id JohnMacFarlane.Pandoc -e
   winget install --id ezwinports.make -e
   ```
2. Close your terminal and open a new Git Bash window, so that both are found. Check with `pandoc --version` and `make --version`.
3. Run builds from Git Bash (the makefile uses Unix commands such as `mv`):
   ```bash
   make all -B
   ```

To run the tests, you also need Python. Set `PYTHONUTF8=1`, or the test script crashes when printing symbols:
```bash
PYTHONUTF8=1 make test
```

### PDF
PDFs are printed by headless Chrome, Edge, or Chromium; there's nothing else to install. Windows already has Edge; on 
Mac, install Chrome if you have none of these.

- `make pdf` prints every HTML file in `output/` to `output/pdf/` (ignored by git). `make all` does this too.
- Browser not found, or want a different one: `BROWSER="/path/to/browser" make pdf`
- `Failed to create ...pdf` or "Permission denied": close the PDF if it's open in a viewer, then retry.
- Layout is controlled by the `@media print` / `@page` rules in `templates/html-stackoverflow/*.css`. After CSS 
changes, run `make all -B` so the HTML is rebuilt.
- Output can differ slightly between Windows and Mac, because installed fonts differ.

## Quick start
- `make all -B`: Output all templates

## Common workflows
### Update reésumé content
Edit content in `content/` and profile data in `data/meta.yml`.

### Converting to output
- `make all -B`: Output all templates
- See: Makefile for commands for specific HTML, DOCX representations, etc.

### Skills
`/customize-from-job-postings` is a Claude Code skill (runs on Opus) that tailors the résumé to job postings. Put the 
posting text files in `notes/_private/job-postings/` and run it. For each unprocessed posting (anything outside 
`_done/`), it customizes the résumé content (usually `data/work-experience.yml`), rebuilds with `make all -B`, writes a 
cover letter to `output/cover-letter.txt`, and commits the changes and outputs to a new branch, without pushing. It also 
copies the outputs and changed source files to `output/_private/customized-from-job-postings/`, then moves the posting to 
`_done/`. Branches and folders are named after the posting's filename and relative path, with special characters 
replaced.

Note, the name of the job posting will generally be the same as the email that first included the posting, or otherwise
the page title on the web.

## Understanding the Pandoc pipeline
### Canonical directories
```
.
├── content/     # Markdown sections: Markdown sections that feed the resume body
├── data/        # Vars: YAML metadata and variant toggles referenced by pandoc
├── defaults/    # Builds: Pandoc default files defining inputs and outputs
├── templates/   # Templates: HTML/DOCX/etc templates and styles applied during builds
└── output/      # Output: Generated artifacts (html, docx) from the make targets
```

### Template flow
Example of HTML template, showing some inputs and how they work together to generate output.

#### 1. The content files
`content/02-summary.md`:
```md
## Summary
MY SUMMARY
```

`content/30-education.md`:
```
## Education
- **SCHOOL 1**: INFO
- **SCHOOL 2**: INFO
```

#### 2. TOC (Table of Contents)
`defaults/html-plain.yaml`
```yaml
input-files:
  - content/02-summary.md
  - content/30-education.md
```

#### 2. Template  
```html
$body$
```

#### Output
```html
<h2 id="summary">Summary</h2>
  <p><MY SUMMARY/p>

<h2 id="education">Education</h2>
<ul>
  <li><strong>SCHOOL 1</strong>: INFO</li>
  <li><strong>SCHOOL 2</strong>: INFO</li>
</ul>
```

## Misc
Some folders are ignored by the system and have special usage.

E.g. `content-alt/` has alternate versions of some files found in `content/`.
