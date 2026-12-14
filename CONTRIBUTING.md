# Contributing to Datebook

Datebook is built spec first (C6) and changes reach `main` in small, reviewed, bisectable steps (C13). The habits here are borrowed from the Linux kernel's [submitting patches](https://docs.kernel.org/process/submitting-patches.html) guide, cut down to what a small app needs. Read the [constitution](docs/constitution.md) before your first change.

## The workflow

1. **Find or write the spec.** Every change belongs to a spec in [`specs/`](specs/README.md), except fixes to docs, tooling and dependencies. New behaviour means a new or updated spec first, merged on its own.
2. **Branch from `main`.** Name it after the spec or the fix: `004-reminders`, `fix/leap-day-digest`, `docs/setup-android`.
3. **Work through the tasks** in the spec's `tasks.md`, ticking them off as you go.
4. **Commit in logical steps** (below). Each commit builds and passes `flutter analyze` and `flutter test`.
5. **Open a pull request** using the template. Keep it to one spec or one fix. Under 400 changed lines of hand-written code is a good size; split anything much bigger.
6. **Review.** The owner reviews every pull request. Continuous integration must be green.
7. **Merge with "Rebase and merge"**, the only merge method Datebook uses. Every commit in the pull request lands on `main` as it is, so each one must stand on its own (see below), and `main` stays a linear history.

## Commits

One logical change per commit: a refactor and the feature that needs it are two commits, and so are a dependency bump and the code that uses it. Every commit must build and pass tests, so `git bisect` can stop anywhere.

```text
reminders: book day-before nudges after the digests

iOS drops any local notification past the 64th, so nudges must never
push a digest out. Book every digest first, then fill the remaining
slots with nudges in date order.

Spec: 004-reminders FR-006
```

- **Subject:** `area: summary`, in the imperative mood ("add", not "added" or "adds"), lower case after the colon, no full stop, at most 72 characters.
- **Body:** what was wrong or missing and why this is the fix, wrapped at 72 columns. Skip it only when the subject says everything.
- **Trailers**, one per line at the end:
  - `Spec: 004-reminders FR-006` links the requirement.
  - `Fixes: 1a2b3c4d5e6f ("dates: compute next occurrence")` names the commit that introduced a bug, with at least 12 characters of its hash.
  - `Refs: #12` for an issue.

Areas are the top-level part of the code or docs a commit touches: `constitution`, `docs`, `specs`, `dates`, `reminders`, `domain`, `db`, `data`, `ui`, `coming-up`, `card-editor`, `circles`, `import`, `export`, `settings`, `l10n`, `ios`, `android`, `build`, `ci`, `deps`. Add a new area in this list when a new feature folder appears.

## Pull requests

- The description says what changed and why, links the spec, and lists how it was tested, including on which devices.
- Behaviour changes update their spec, and any doc they make wrong, in the same pull request (C6).
- Screens copy the [screen checklist](docs/design/ux-guidelines.md#screen-checklist).
- Date and time changes copy the [date and time checklist](docs/guides/date-and-time.md#review-checklist).
- No generated files, no commented-out code, no stray debug output.

## Dependencies

Each new package needs an entry in [decisions](docs/architecture/decisions.md) first (C1). Upgrades go in their own pull request with the subject `deps: ...`, and the body lists anything in the changelogs that affects Datebook.

## Documentation

- Docs live next to the code in `docs/` and `specs/`, and change in the same pull request as the behaviour they describe.
- Each fact has one home. Link to it instead of repeating it.
- Every external claim links its source. Prefer the platform's own documentation.
- Write for someone who has never seen the project, including a coding agent. If they would need to ask, the doc is missing something.

## Repository settings

These GitHub settings back the workflow above:

- **Settings → General → Pull Requests:** allow rebase merging only (merge commits and squash merging off), and automatically delete head branches.
- **Settings → Rules (or Branches) for `main`:** require a pull request before merging, require linear history, and require the CI checks to pass.

## Changing the constitution

See [changing this document](docs/constitution.md#changing-this-document).
