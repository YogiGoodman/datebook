# Datebook

Datebook keeps the birthdays, anniversaries and remembrance days of the people you care about. It shows them as a stack of cards, soonest first, and sends one quiet note a week before each month that has dates in it. Everything stays on your phone: no account, no server, no analytics.

Built with Flutter for iPhone, iPad, Mac (running the iPad app) and Android.

## Status

Specs and standards are in place; the app is being built spec by spec. See the [roadmap](specs/roadmap.md).

## Getting started

```sh
git clone https://github.com/YogiGoodman/datebook.git
cd datebook
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

You need the Flutter version pinned in `pubspec.yaml`, plus Xcode for iOS and Android Studio for Android. [Setup](docs/setup.md) has the details and troubleshooting.

## How this repository works

- [Constitution](docs/constitution.md): the rules every change follows.
- [Specs](specs/README.md): what to build, one folder per feature, with acceptance criteria.
- [Docs](docs/README.md): architecture, standards, design and guides.
- [Contributing](CONTRIBUTING.md): workflow, commits and pull requests.
- [AGENTS.md](AGENTS.md): the short version for coding agents.
