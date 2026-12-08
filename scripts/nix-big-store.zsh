nix path-info -rs /run/current-system | sort -rnk2 | head | numfmt --field=2 --to=iec-i --suffix=B | sed -E 's|^/nix/store/(.{6})[a-z0-9]+-|\1-|' | column -t -R 2
