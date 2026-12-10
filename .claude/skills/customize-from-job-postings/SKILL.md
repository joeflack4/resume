---
name: customize-from-job-postings
description: Given some job posting text files as input, create custom resumes and other outputs such as cover letters on specific branches.
model: opus
disable-model-invocation: false
---

You will find inputs in the job posting dir:
`notes/_private/job-postings/`

Please look at each recursively through this dir and find all job postings that have not yet been processed (i.e. all 
contents other than anything in `_done/`). They'll probably be in the form of `path/to/POSTING.txt`

**Sub-agents**
Use a separate sub-agent (model: opus) for each posting. Run them one at a time,
and wait for each to finish before starting the next. Give each one the posting
path and all the steps in this skill.

**Rules (pass these to each sub-agent)**
- Never invent experience, skills, titles, dates or metrics. Only reword, reorder, emphasize or trim what's true.
- Commented-out content is truthful; feel free to activate it where it helps.
- When copying outputs, skip `_private/` and `variations/`. PDFs go in a `pdf/` subfolder.
- Switch back to `main` when done.

## For each posting, create:
### 1) Create custom resume content
Probably will only need to update `work-experience.yml`, maybe `meta.yml`; use your judgement

Then run `make all -B`

### 2) A cover letter
  Make this one your own. Commit it as `output/cover-letter.txt` 

## And for each set of these, do:
### 1) Commit the changes to a branch
- Start each new branch from `main`, not from the previous posting's branch
- Don't push
- Include outputs

### 2) `output/_private/customized-from-job-postings/POSTING/`
- Copy over all the outputs here
- Copy over any of the source files you changed (e.g. `work-experience.yml`)

### 3) Move the inputs into `notes/_private/job-postings/_done/`

### 4) Update `output/_private/customized-from-job-postings/analysis.md`
Append an H2 section header with the job posting name.

Then in the body, rank how good of a match you think this job is from 1 to 10.

Give a summary of a few sentences max about what the job is about, including industry, a few core skills, and 
role & responsibility level (e.g. standard IC, senior, tech lead, or something else).

Give a summary of a few sentences max about what you changed.

List the skills in the posting that I don't have.

List the skills that you feel I'm maybe not strong in.

Optional: Give a few bulleted points of non-obvious advice, such as things to ask or keep in mind for an interview. 

### A note on naming for sections 1 and 2 above
Name branch and folder according to the filename and relative path. e.g.:
input:
`2026-12-07/Hiring : Senior Python Full Stack Engineer – Enterprise Data Platform.txt`

output:
`2026-12-07/Hiring---Senior-Python-Full-Stack-Engineer-–-Enterprise-Data-Platform`

Drop the `.txt` extension from branch and folder names.

Be cognizant of special chars.

## Nuances
### Variations
Job-level bullets in `work-experience.yml` only render in the no-project-details variant; the other variants render only project-level bullets, so put content you want visible under a project and check the built HTML.
