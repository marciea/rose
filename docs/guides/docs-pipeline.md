# Publishing these docs

How a change to a Markdown file becomes a page on this site, and how to run the same build locally.

## The flow

```mermaid
flowchart LR
    Edit["Edit notes in Obsidian"] --> PR["Push branch, open pull request"]
    PR --> Check["GitHub Actions: build with --strict"]
    Check -->|merge to main| Deploy["GitHub Actions: deploy"]
    Deploy --> Pages["GitHub Pages site"]
    Pages -.->|planned| Wiki["Wiki.js on Oceans pulls the repo"]
```

## The pieces

| File | Job |
| --- | --- |
| `docs/` | The Markdown source. Everything published lives here |
| `mkdocs.yml` | Site settings, theme, navigation and Markdown extensions |
| `requirements.txt` | Pinned versions of MkDocs, the Material theme and the callouts plugin |
| `.github/workflows/docs.yml` | The pipeline: build on every push and pull request, deploy only from `main` |
| `.github/dependabot.yml` | Weekly pull requests to update the action versions and Python packages |

The callouts plugin turns Obsidian-style callouts (`> [!note]`) into styled boxes, so notes written in Obsidian look right on the site too.

## One-time setup

1. Push the `docs/reorganization` branch and open a pull request. The **build** job runs on it; the deploy job does not.
2. In the repository on GitHub: **Settings**, **Pages**, **Build and deployment**, set **Source** to **GitHub Actions**.
3. Merge the pull request to `main`.
4. Open the **Actions** tab, pick the **Docs** run, and wait for both jobs to go green.
5. The site is at `https://marciea.github.io/rose/`.

## Preview locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
mkdocs serve
```

Open `http://127.0.0.1:8000`. The page reloads when a file is saved. `mkdocs build --strict` runs the same check as the pipeline: it fails on warnings such as a navigation entry pointing at a missing file.

## When it breaks

| Symptom | Likely cause |
| --- | --- |
| The site URL gives a 404 | Pages source is not set to GitHub Actions, or the first deploy has not finished |
| The build job fails on `--strict` | Read the first warning in the log. Usually a file listed in `nav` that does not exist |
| The deploy job is skipped | The run was not on `main`. The `github-pages` environment only accepts deployments from `main` by default |
| A step fails with "unable to resolve action" | The action version in the workflow does not exist. Check the action's releases page and use the latest major version |
| Callouts show up as plain `[!note]` text | The `callouts` plugin is missing from `mkdocs.yml` or `requirements.txt` |

## Why Material for MkDocs

Material for MkDocs went into maintenance mode in November 2025, with its authors moving to a successor called Zensical. Material still builds fine, and it is the combination tested with these notes: callouts, Mermaid diagrams and tables all render. Zensical reads the same `mkdocs.yml`, but it does not convert Obsidian callouts as of this writing, so it is not used here yet. Switching later should mostly mean changing `requirements.txt` and the build command.

## Phase 2: Wiki.js (planned, not built)

The idea is for Wiki.js on Oceans to show the same pages inside the lab at `wiki.rose.internal`, pulling from this repository so there is still one source of truth. Wiki.js has a Git storage module with a sync direction option, and pull-only is the setting to use so nothing edited in Wiki.js can diverge from the repository.

Open questions to answer when Oceans is running Wiki.js:

- Does Wiki.js import a repository whose pages live in a `docs/` subfolder, or does it need the repository root?
- Does it render Mermaid diagrams and Obsidian callouts, or only the site does?
- Does Wiki.js need its own deploy key on the repository?

This section gets rewritten as a proper guide once it is built.
