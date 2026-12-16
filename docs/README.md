# Datebook docs

How Datebook is built and why. Specs (what to build) live in [`../specs/`](../specs/README.md).

## Read in this order

1. [Constitution](constitution.md): the thirteen rules. Everything else follows from them.
2. [Architecture overview](architecture/overview.md): layers, data flow, state, errors.
3. [Folder structure](architecture/folder-structure.md): where every file goes, and naming.
4. [Date and time guide](guides/date-and-time.md): required reading before touching any date, time, zone or format.
5. [Coding standards](standards/coding.md), [testing standards](standards/testing.md) and [writing standards](standards/writing.md).
6. [UX guidelines](design/ux-guidelines.md) and the [design system](design/design-system.md), before touching any screen.
7. [Setup](setup.md), to run the app.

## Everything here

| Folder | What it holds |
|---|---|
| [`constitution.md`](constitution.md) | The rules (C1 to C13) and how to change them |
| [`setup.md`](setup.md) | From a fresh clone to the app on a phone |
| [`architecture/`](architecture/) | [Overview](architecture/overview.md), [folder structure](architecture/folder-structure.md), [data model](architecture/data-model.md), [decisions](architecture/decisions.md) (A1 onwards) |
| [`standards/`](standards/) | [Coding](standards/coding.md), [testing](standards/testing.md) and [writing](standards/writing.md) |
| [`guides/`](guides/) | [Date and time](guides/date-and-time.md) |
| [`design/`](design/) | [UX guidelines](design/ux-guidelines.md) and [design system](design/design-system.md) |
| [`reference/`](reference/) | The pre-build documents the specs cite: [v1 architecture plan](reference/v1-architecture-plan.md), [pre-build review](reference/pre-build-review.md), [UX decision log](reference/ux-decision-log.md) (D01 to D79) |

## How these docs are kept

- **One home per fact.** If something is written in two places, one of them links to the other. Values live in the UX decision log and the design system; rules in the constitution; reasons in the decision records.
- **Cited.** Claims about platforms, guidelines and libraries link the official source.
- **Changed with the code.** A pull request that changes behaviour changes its spec and any doc it makes wrong (C6).
- **Numbered so they can be cited.** Constitution articles are C1 to C13, architecture decisions A1 onwards, UX decisions D01 to D79, and spec requirements FR-001 and SC-001 within each spec.
- **Reproducible.** The bar is that someone with only this repository could rebuild the app and get the same result. When a review question shows a gap, the answer goes into the docs, not just the thread.
