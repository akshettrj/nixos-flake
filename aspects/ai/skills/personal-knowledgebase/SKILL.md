---
name: personal-knowledgebase
description: Read and update the user's personal knowledgebase (Obsidian vault) of project state, decisions, gotchas and reusable technical facts. Use when starting work in one of the user's personal project repos, when a work session changed such a project, when a non-obvious trap or decision is worth keeping, or when the user mentions their kb, vault, knowledgebase, project hub or inbox. Never use for Sprinklr or other employer work.
---

# Personal knowledgebase

The vault is at `~/.local/share/personal-knowledgebase` on every device (a link that the
vault's `setup.sh` creates). Its `CLAUDE.md` is the contract for folders, note format, sync and
commits. Read it before you write anything; this skill only says when to use the vault.

If the link is missing, tell the user that this device is not set up: clone
`git@github.com:akshettrj/Personal-Knowledgebase.git`, then run
`bash 00-meta/setup.sh <device-name> <folder-with-repos> ...` in it. Then continue the task
without the vault.

## Scope check

Personal projects only. If the repo is under a `sprinklr` folder, or its remote belongs to an
employer, stop here: do not read from or write to the vault.

## Start of work on a project

1. Get the notes from the other devices:
   `bash ~/.local/share/personal-knowledgebase/00-meta/sync.sh`.
   If it fails, report the message and continue with the local notes.
2. Find the hub by git remote, because folder names differ between devices:
   ```sh
   cd ~/.local/share/personal-knowledgebase/ &&
     grep -rl "^repo:.*<owner>/<repo>" 20-projects 40-learning
   ```
   With no remote, search for the folder name instead.
3. Read the hub: `State`, `Next step`, `Gotchas`, and the linked notes that matter for the task.
   The code outranks the note.
4. If a personal project has no hub, offer to create one. Do not create hubs for third-party
   clones or throwaway repos.

## End of work on a project

Update the vault when the session produced something that is still useful in a month: a changed
state or next step, a trap that cost time, a decision, a fact that other projects can use, or
the user's reasons. Skip it for questions, trivial edits, and anything that the repo's own docs
or git history already record.

Follow `## Write` in the contract: update the existing note, lint, commit only your files, then
`sync.sh`. Tell the user which notes changed.
