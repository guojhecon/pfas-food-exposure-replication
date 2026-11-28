# Stata environment

The manuscript models are written for Stata 18 and begin with `version 18.0`
through the shared configuration or dependency check. The workflow was tested
with Stata 18 and the following commands:

| Command | Tested version | Source |
|---|---:|---|
| `reghdfe` | 6.12.3 (8 Aug 2023) | SSC |
| `ftools` | 2.49.1 (8 Aug 2023) | SSC dependency of `reghdfe` |
| `esttab` | 2.1.1 (10 Jun 2022) | `estout` package from SSC |
| `oaxaca` | 4.1.1 (24 Apr 2023) | SSC |
| `wildbootstrap` | 1.2.2 (22 Feb 2023) | official Stata 18 command |

For a Stata 18 installation that does not yet contain the community packages,
install them interactively once:

```stata
ssc install ftools
ssc install reghdfe
ssc install estout
ssc install oaxaca
```

`wildbootstrap` ships with Stata 18 and should not be installed from SSC. Run
the following from the replication-package root to check the installed Stata
commands:

```bash
/Applications/Stata/StataMP.app/Contents/MacOS/StataMP -b do config/01_check_stata_dependencies.do
```

Stata's `version 18.0` statement controls command-language compatibility; the
dependency-check batch log records the locally resolved ado files.
