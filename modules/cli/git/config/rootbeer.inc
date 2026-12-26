[include]
	path = common.inc

[core]
	pager = delta

[delta]
	line-numbers = true
	navigate = true
	side-by-side = true
	zero-style = dim syntax

[interactive]
	diffFilter = delta --color-only

# Keep the work identity, signing keys and credentials local.
[include]
	path = local.inc
