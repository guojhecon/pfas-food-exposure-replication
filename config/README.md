# Configuration

- `environment.yml`: Python environment.
- `00_stata_config.do`: simple Stata paths for the same folder framework.
- `01_check_stata_dependencies.do`: required Stata package check.
- `STATA_ENVIRONMENT.md`: tested Stata and package versions.

Python paths are edited in `../code/project_paths.py`. Stata cannot import a
Python file, so its matching path placeholders are the first lines of
`00_stata_config.do`. Both default to `data/raw`, `data/processed`, and
`output` inside the public package.

No user-specific absolute path is stored in the public package.
