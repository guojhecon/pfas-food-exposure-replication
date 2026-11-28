version 18.0
set more off

do "config/00_stata_config.do"

local required_commands "reghdfe ftools esttab oaxaca wildbootstrap"
local missing ""

display as text "Stata dependency check"
display as text "Stata version: `c(stata_version)'"
display as text "Edition: `c(flavor)'"

foreach command of local required_commands {
    capture which `command'
    if _rc {
        display as error "MISSING: `command'"
        local missing "`missing' `command'"
    }
    else {
        display as result "FOUND: `command'"
        which `command'
    }
}

if trim("`missing'") != "" {
    display as error "Missing required Stata commands:`missing'"
    exit 499
}

display as result "STATA_DEPENDENCY_CHECK: PASS"
exit, clear
