# Contributing to Datebook

Datebook is built spec first (C6) and changes reach `main` as small, reviewed, bisectable commits (C13): one squashed commit per pull request, on a linear history. The commit habits are borrowed from the Linux kernel's [submitting patches](https://docs.kernel.org/process/submitting-patches.html) guide, cut down to what a small app needs. Read the [constitution](docs/constitution.md) before your first change.

## The workflow

1. **Find or write the spec.** Every change belongs to a spec in [`specs/`](specs/README.md), except fixes to docs, tooling and dependencies. New behaviour means a new or updated spec first, merged on its own.
2. **Branch from `main`.** Name it after the spec or the fix: `004-reminders`, `fix/leap-day-digest`, `docs/setup-android`.
3. **Work through the tasks** in the spec's `tasks.md`, ticking them off as you go. Commit on the branch as often as helps you; those commits are squashed away.
   If the work needs to differ from the spec, its plan or a decision it cites, raise it with the owner before building it, never silently, and record the outcome in the spec or the decision log in the same pull request (C6).
   A review suggestion is checked against the roadmap and the later specs first: if one already covers it, the reply points there and it waits for that spec (C1, C6).
4. **Open a pull request** using the template. One pull request is one logical change, because it becomes one commit on `main`: one spec's slice, one fix, or one dependency bump. Under 400 changed lines of hand-written code is a good size; split anything much bigger into several pull requests.
5. **Write the title and description as the commit message** (below). They are what `main` keeps.
6. **Review.** The owner reviews every pull request. Continuous integration must be green.
7. **Merge with "Squash and merge"**, the only merge method Datebook uses. GitHub turns the title into the commit subject and the description into its body. Check both in the merge box before confirming, and delete the `<!-- -->` comments and checklists from the body.

## The commit on `main`

Every pull request lands as one commit, so `main` reads as a list of whole changes and `git bisect` can stop on any of them. Its message comes from the pull request:

```text
reminders: book day-before nudges after the digests (#12)

iOS drops any local notification past the 64th, so nudges must never
push a digest out. Book every digest first, then fill the remaining
slots with nudges in date order.

Spec: 004-reminders FR-006
```

- **Title (the subject):** `area: summary`, in the imperative mood ("add", not "added" or "adds"), lower case after the colon, no full stop, at most 72 characters including the ` (#12)` GitHub adds.
- **Description (the body):** what was wrong or missing and why this is the fix. Keep it to the "What and why" section of the template; the testing checklist stays on the pull request.
- **Trailers**, one per line at the end of the description:
  - `Spec: 004-reminders FR-006` links the requirement.
  - `Fixes: 1a2b3c4d5e6f ("dates: compute next occurrence (#9)")` names the commit that introduced a bug, with at least 12 characters of its hash.
  - `Refs: #12` for an issue.

Areas are the top-level part of the code or docs a change touches: `constitution`, `docs`, `specs`, `dates`, `reminders`, `domain`, `db`, `data`, `ui`, `coming-up`, `card-editor`, `circles`, `import`, `export`, `settings`, `l10n`, `ios`, `android`, `build`, `ci`, `deps`, `tool`. Add a new area to this list when a new feature folder appears. A pull request that builds a whole spec uses the spec's main area, such as `build:` for spec 001 or `reminders:` for spec 004.

## Pull requests

- The description says what changed and why, links the spec, and lists how it was tested, including on which devices.
- Behaviour changes update their spec, and any doc they make wrong, in the same pull request (C6).
- Screens copy the [screen checklist](docs/design/ux-guidelines.md#screen-checklist).
- Date and time changes copy the [date and time checklist](docs/guides/date-and-time.md#review-checklist).
- No generated files, no commented-out code, no stray debug output.

## Dependencies

Each new package needs an entry in [decisions](docs/architecture/decisions.md) first (C1). Upgrades go in their own pull request titled `deps: ...`, and the body lists anything in the changelogs that affects Datebook.

## Documentation

- Docs live next to the code in `docs/` and `specs/`, and change in the same pull request as the behaviour they describe.
- When you hit a setup, build or tooling problem and solve it, update [setup](docs/setup.md) (and its troubleshooting table) in the same pull request as the fix, or in its own `docs:` pull request if there is no code change. A step that didn't work as written is a docs bug.
- Each fact has one home. Link to it instead of repeating it.
- Every external claim links its source. Prefer the platform's own documentation.
- Write for someone who has never seen the project, including a coding agent. If they would need to ask, the doc is missing something.

## Repository settings

These GitHub settings back the workflow above:

- **Settings → General → Pull Requests:** allow squash merging only (merge commits and rebase merging off), set the default squash commit message to "Pull request title and description", and automatically delete head branches.
- **Settings → Rules (or Branches) for `main`:** require a pull request before merging, require linear history, and require the CI checks to pass.

## Changing the constitution

See [changing this document](docs/constitution.md#changing-this-document).
