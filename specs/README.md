# Specs

Every feature is specified before it is built (C6). This is a light version of [GitHub Spec Kit](https://github.com/github/spec-kit): the same documents and conventions, without its CLI or agent command files ([A13](../docs/architecture/decisions.md#a13-lightweight-spec-driven-development)).

The [roadmap](roadmap.md) lists every spec in build order.

## One folder per feature

```text
specs/
├── roadmap.md
├── _templates/                  Copy these to start a feature
└── 004-reminders/
    ├── spec.md                  What and why: user stories, acceptance scenarios, requirements
    ├── plan.md                  How: files, types, decisions, test plan
    └── tasks.md                 The ordered steps, ticked off as they land
```

Folders are numbered in the order they are planned, with a short kebab-case name. Numbers are never reused.

## The flow

| Step | Document | Who | Done when |
|---|---|---|---|
| 1. Specify | `spec.md` | Owner, with any agent | Stories, scenarios and requirements are written; no `[NEEDS CLARIFICATION]` markers remain; status is **Accepted** |
| 2. Plan | `plan.md` | Whoever builds it | Every requirement maps to files and tests; any new package has a decision entry |
| 3. Tasks | `tasks.md` | Whoever builds it | Tasks are small steps in dependency order; a spec with many tasks is built in several pull requests |
| 4. Build | Code and tests | Whoever builds it | Every task ticked, every acceptance scenario has a passing test, status is **Done** |

Steps 1 to 3 can land in one pull request for a small feature. A spec is merged on its own before its code, so the review of the "what" is separate from the review of the "how".

## Writing a spec

- **User stories** are prioritised P1, P2, P3. Each one is independently testable: build only the P1 stories and you still have something that works.
- **Acceptance scenarios** use Given, When, Then. They are the acceptance criteria; each becomes at least one test.
- **Functional requirements** are numbered `FR-001` and use MUST, SHOULD and MAY ([RFC 2119](https://www.rfc-editor.org/rfc/rfc2119)).
- **Success criteria** are numbered `SC-001` and are measurable.
- **Sources.** Every requirement that comes from a decision cites it (`D70`, `C4`, `A7`). Specs don't repeat values that live in the decision log or design system; they link them.
- **Unknowns** are marked `[NEEDS CLARIFICATION: question]` and resolved before the spec is accepted.
- **Out of scope** is listed explicitly, so it can't creep back in.

## Statuses

`Draft` → `Accepted` → `In progress` → `Done`. A spec that is replaced says **Superseded by NNN**. Change a Done spec only with the code that changes its behaviour.

## Reproducibility

The test of a spec is whether someone with only this repository's docs could build the feature and get the same result. If a reviewer has to ask "how should this behave when...", the answer goes into the spec.
