# Rocky 9 apps

This repository builds open-source Rust desktop apps on Rocky Linux 9 x86-64 and publishes them as GitHub Releases. Building there pins the runtime floor to Rocky 9's glibc 2.34; the upstream Linux releases are built on Ubuntu 22.04 and require glibc 2.35.

| App | Upstream |
| --- | --- |
| FigCraft, interface design and prototyping | [storytold/figcraft](https://github.com/storytold/figcraft) |
| SolidCraft, parametric 3D CAD | [tangency-labs/solidcraft](https://github.com/tangency-labs/solidcraft) |

Each release contains:

- `figcraft-<version>-linux-x86_64.tar.gz`: FigCraft and its command-line tools.
- `solidcraft-<version>-linux-x86_64.tar.gz`: SolidCraft and its command-line launcher.
- `solidcraft-cli-<version>-linux-x86_64.tar.gz`: the standalone SolidCraft CLI, for headless use.
- `figcraft-<version>-typst-linux-x86_64.tar.gz`: the official Typst x86-64 musl CLI, a pinned package cache, and the Typst showcase documents.
- `SHA256SUMS.txt`: checksums for all archives.

The app archives are made by each project's own Linux packager and unpack to a `bin/` and `share/` tree.

## Making a release

The upstream versions are pinned in the `env` block of `.github/workflows/release.yml`. Push a `v*` tag to build and release them, or run the workflow by hand to choose the release tag and override the upstream refs. Release tags belong to this repository and are independent of the app versions.

## Building locally

On Rocky Linux 9 x86-64, install the packages listed in the workflow and the Rust toolchain given there for the app, then run:

    scripts/build-app-rocky9.sh figcraft|solidcraft /path/to/source

FigCraft also needs `storytold/craft-fonts`, at the revision pinned in the workflow, checked out into `craft-fonts` inside its source.

To assemble the Typst bundle, run `scripts/build-typst-bundle.sh /path/to/typst /path/to/output [FIGCRAFT_VERSION]` on Linux x86-64; the compiler needs network access once to populate the package cache.

## Licenses

The MIT license in this repository covers its release workflow, packaging scripts, and Typst showcase. It does not replace the upstream licenses of FigCraft or SolidCraft, or the separate licenses of bundled Typst packages. This project does not claim ownership of any of them.
