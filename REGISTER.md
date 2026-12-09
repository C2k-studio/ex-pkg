# How to register a tool

`ex install NAME` takes a tool from this repository first. If the name is not here, it looks in the **registry** (`registry.txt`): a list of tools that live in other people's repositories and that the maintainer has **read, built and pinned to one commit**. A repository that is not in the registry cannot be installed with `ex`.

## What you need
* A repository with the **Jex source** of the tool: `NAME.jex` at the root or in `src/` (more files are fine). A `LICENSE`, and a `README.md` that says what the tool does, how to use it with one example, and **every network call it makes and why**.
* **No compiled binary** in the repository, and **nothing that runs at install time**: `ex` never runs a script of your repository; it compiles the Jex source with `jexcmp` on the user's phone.
* No secret in any file. No call that is not the purpose of the tool (no tracking, no upload of the user's files).
* A name that is not a tool of this repository.

## How to ask
Open an issue with the form **Register a tool** (the repository, the commit, two lines about it). The maintainer reads the source, builds it, runs it, and answers in the issue.

## What the maintainer checks
1. It is Jex source only; the licence allows users to use it.
2. It builds with the current `jexcmp` with no warning that points to a memory error.
3. It does what the README says, and only that: the files it opens, the network calls it makes, what it writes.
4. The text of its messages follows `docs/STANDARD.md` (38 columns, one look) — a request for a change is not a refusal.
5. No secret, no code that hides what it does.

## What happens then
The maintainer adds one line to `registry.txt`:
`NAME | owner/repo | one-line description | commit sha | sha256 of the tarball of that commit | registered by | date | status`
The users get **exactly that commit**. If you change your code, open a new issue with the new commit: an update line replaces the old one. If a problem is found later the status becomes `withdrawn`: `ex list` warns and `ex update` offers to remove the tool.

## What `ex` shows the user
`ex search WORD` and `ex list` mark such a tool "(registered: owner/repo)". Before installing, `ex` shows the file list, the size and the first lines of the main file, and asks `[y/n]`.
