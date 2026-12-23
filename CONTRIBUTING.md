# How to contribute to libattachdmg

Follow these guidelines when contributing to libattachdmg.

## General Guidelines

- Follow the coding standards and rules for each file type.
- Ensure all code passes linting and tests before submitting a pull request.
- Write clear commit messages and document your changes in the changelog if relevant.
- Contributors are listed in `package.json`.
- Update relevant fields in `.wiswa.jsonnet` such as authors, dependencies, etc.
- All contributed code must have a license compatible with the project's license (MIT).
- Add missing words to `.vscode/dictionary.txt` as necessary (sorted and lower-cased).

## Development Environment

- Use [vcpkg](https://vcpkg.io/) to manage C/C++ dependencies.
  - Install dependencies with `vcpkg install`.
  - Add a dependency with `vcpkg install <package>`.
- Use [Yarn](https://yarnpkg.com/) to install Node.js dependencies. Run `yarn`.
- Install [pre-commit](https://pre-commit.com/) and make sure it is enabled by running
  `pre-commit install` in the repository checkout.

## Quality Assurance & Scripts

The following scripts are available via `yarn` (see `package.json`):

- `yarn qa` runs all QA checks (type checking, linting, spelling, formatting).
- `yarn check-formatting` checks code formatting.
- `yarn format` formats code.
- `yarn check-spelling` runs the spell checker.

All scripts must pass before a code change is accepted.

## Markdown Guidelines

- `<kbd>` tags are allowed.
- Headers do not have to be unique if in different sections.
- Line length rules do not apply to code blocks.
- See [Markdown instructions] for more.

## JSON, YAML, TOML, INI Guidelines

- JSON and YAML files should generally be recursively sorted by key.
- In TOML/INI, `=` must be surrounded by a single space on both sides.
- See [JSON/YAML guidelines] and [TOML/INI guidelines] for more details.

## Submitting Changes

Do not submit PRs solely for dependency bumps. Wiswa and Dependabot handle dependency bumps.

1. Fork the repository and create your branch from `master`.
2. Ensure your code follows the guidelines on this page.
3. Run all tests and QA scripts (`yarn qa`). Be certain pre-commit runs on your commits. These
   commands build and run the tests:

   ```sh
   cmake -S . -B build -DBUILD_TESTS=ON
   cmake --build build
   ctest --test-dir build --output-on-failure
   ```

4. Submit a pull request with a clear description of your changes.

[Markdown instructions]: .claude/rules/markdown.md
[JSON/YAML guidelines]: .claude/rules/json-yaml.md
[TOML/INI guidelines]: .claude/rules/toml-ini.md
