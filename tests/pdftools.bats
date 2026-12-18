#!/usr/bin/env bats

PDFTOOLS_BIN="$BATS_TEST_DIRNAME/../pdftools"
INSTALL_SH="$BATS_TEST_DIRNAME/../install.sh"

setup() {
    WORK="$BATS_TEST_TMPDIR/work"
    REMOTES="$WORK/remotes"
    REPOS="$WORK/repos"
    BINDIR="$WORK/bin"
    SUITE_CLONE="$REPOS/pdftools"
    mkdir -p "$REMOTES" "$REPOS" "$BINDIR"

    export GIT_AUTHOR_NAME="Test User"
    export GIT_AUTHOR_EMAIL="test@example.com"
    export GIT_COMMITTER_NAME="Test User"
    export GIT_COMMITTER_EMAIL="test@example.com"
    export PDFTOOLS_GITHUB_BASE="file://$REMOTES"
    export PDFTOOLS_REPOS_DIR="$REPOS"
    export PDFTOOLS_BIN_DIR="$BINDIR"
    export PDFTOOLS_ZSH_COMPLETION_DIR="$WORK/zsh-comp"
    export PDFTOOLS_BASH_COMPLETION_DIR="$WORK/bash-comp"
    unset PDFTOOLS_CHANNEL || true
    unset PDFTOOLS_PREFIX || true
    unset PDFTOOLS_VERSIONS_FILE || true
}

# Create a bare remote repo for a tool with initial tag and executable script.
make_tool_remote() {
    local tool="$1" tag="${2:-}" branch="${3:-master}" extra_makefile="${4:-}"
    local src="$WORK/src-$tool"
    local bare="$REMOTES/$tool.git"

    mkdir -p "$src"
    git -C "$src" init --quiet -b "$branch"
    cat > "$src/$tool" <<EOF
#!/usr/bin/env bash
echo "$tool ${tag:-head}"
EOF
    chmod +x "$src/$tool"

    if [ -n "$extra_makefile" ]; then
        printf '%s\n' "$extra_makefile" > "$src/Makefile"
    fi

    git -C "$src" add .
    git -C "$src" commit --quiet -m "init $tool"
    if [ -n "$tag" ]; then
        git -C "$src" tag "$tag"
    fi

    git clone --quiet --bare "$src" "$bare"
    git -C "$bare" symbolic-ref HEAD "refs/heads/$branch"
    rm -rf "$src"
}

# Push a new commit (and optional tag) to a bare remote repo.
push_tool_commit() {
    local tool="$1" msg="$2" tag="${3:-}" branch="${4:-master}"
    local tmp="$WORK/push-$tool-$RANDOM"
    git clone --quiet "$REMOTES/$tool.git" "$tmp"
    git -C "$tmp" checkout --quiet "$branch"
    printf '# %s\n' "$msg" >> "$tmp/$tool"
    git -C "$tmp" add .
    git -C "$tmp" commit --quiet -m "$msg"
    if [ -n "$tag" ]; then
        git -C "$tmp" tag "$tag"
        git -C "$tmp" push --quiet origin "$branch" "$tag"
    else
        git -C "$tmp" push --quiet origin "$branch"
    fi
    rm -rf "$tmp"
}

# Create a standalone pdftools suite repo + bare remote for self-update tests.
setup_isolated_suite() {
    local versions_content="$1"
    local src="$WORK/src-pdftools"
    local bare="$REMOTES/pdftools.git"

    mkdir -p "$src"
    cp "$PDFTOOLS_BIN" "$src/pdftools"
    cp "$INSTALL_SH" "$src/install.sh"
    chmod +x "$src/pdftools" "$src/install.sh"
    printf '%s\n' "$versions_content" > "$src/VERSIONS"

    git -C "$src" init --quiet -b master
    git -C "$src" add .
    git -C "$src" commit --quiet -m "init suite"
    git clone --quiet --bare "$src" "$bare"
    git -C "$bare" symbolic-ref HEAD refs/heads/master
    rm -rf "$src"

    git clone --quiet "$bare" "$SUITE_CLONE"
}

# --- basic CLI flags & errors -------------------------------------------------

@test "no arguments exits 1 and prints usage to stderr" {
    run "$PDFTOOLS_BIN"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage: pdftools"* ]]
}

@test "--help and -h print usage and exit 0" {
    run "$PDFTOOLS_BIN" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: pdftools"* ]]
    [[ "$output" == *"install"* ]]
    [[ "$output" == *"doctor"* ]]

    run "$PDFTOOLS_BIN" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: pdftools"* ]]
}

@test "subcommand help works via --help and help subcommand" {
    run "$PDFTOOLS_BIN" install --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: pdftools install"* ]]

    run "$PDFTOOLS_BIN" help doctor
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: pdftools doctor"* ]]
}

@test "--version and -V print version and git info" {
    run "$PDFTOOLS_BIN" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdftools "* ]]
    [[ "$output" == *"git version"* ]]

    run "$PDFTOOLS_BIN" -V
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdftools "* ]]
}

@test "unknown command exits 1 with prefixed error" {
    run "$PDFTOOLS_BIN" boguscmd
    [ "$status" -eq 1 ]
    [[ "$output" == *"pdftools: unknown command 'boguscmd'"* ]]
}

@test "unknown option exits 1 with prefixed error" {
    run "$PDFTOOLS_BIN" --not-a-flag status
    [ "$status" -eq 1 ]
    [[ "$output" == *"pdftools: unknown option '--not-a-flag'"* ]]
}

@test "unknown tool name exits 1 with prefixed error" {
    run "$PDFTOOLS_BIN" status nonexistenttool
    [ "$status" -eq 1 ]
    [[ "$output" == *"pdftools: unknown tool 'nonexistenttool'"* ]]
}

# --- install ------------------------------------------------------------------

@test "install default pinned mode installs only pinned tools and links pdftools" {
    make_tool_remote pdfa4 v1.1.0
    make_tool_remote pdfocr v1.3.0
    make_tool_remote pdfclean ""
    setup_isolated_suite $'pdfa4=v1.1.0\npdfocr=v1.3.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]
    [ -L "$BINDIR/pdftools" ]
    [ -L "$BINDIR/pdfa4" ]
    [ -L "$BINDIR/pdfocr" ]
    [ ! -e "$BINDIR/pdfclean" ]
    [ ! -d "$REPOS/pdfclean" ]
    [ "$(git -C "$REPOS/pdfa4" describe --tags --exact-match HEAD)" = "v1.1.0" ]
    [ "$(git -C "$REPOS/pdfocr" describe --tags --exact-match HEAD)" = "v1.3.0" ]
}

@test "install --all in pinned mode skips unpinned tools without error" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --all
    [ "$status" -eq 0 ]
    [ -L "$BINDIR/pdfa4" ]
    [[ "$output" == *"pdfclean: skipped (not pinned in VERSIONS)"* ]]
}

@test "install explicit unpinned tool in pinned mode fails with --head hint" {
    make_tool_remote pdfclean ""
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install pdfclean
    [ "$status" -eq 1 ]
    [[ "$output" == *"not pinned in VERSIONS"* ]]
    [[ "$output" == *"--head"* ]]
}

@test "install --head installs unpinned tool from default branch and runs make deps" {
    local mk
    mk=$'deps:\n\tmkdir -p .venv/bin\n\tprintf "#!/usr/bin/env bash\\necho mock-py\\n" > .venv/bin/python\n\tchmod +x .venv/bin/python'
    make_tool_remote pdfclean "" master "$mk"
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --head pdfclean
    [ "$status" -eq 0 ]
    [ -L "$BINDIR/pdfclean" ]
    [ -x "$REPOS/pdfclean/.venv/bin/python" ]
    [ "$(git -C "$REPOS/pdfclean" symbolic-ref --short HEAD)" = "master" ]
}

@test "install --head --no-deps skips make deps" {
    local mk
    mk=$'deps:\n\tmkdir -p .venv/bin\n\ttouch .venv/bin/python'
    make_tool_remote pdfclean "" master "$mk"
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --head --no-deps pdfclean
    [ "$status" -eq 0 ]
    [ -L "$BINDIR/pdfclean" ]
    [ ! -e "$REPOS/pdfclean/.venv" ]
}

@test "install --dry-run previews actions without changing filesystem" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"[dry-run]"* ]]
    [ ! -d "$REPOS/pdfa4" ]
    [ ! -e "$BINDIR/pdfa4" ]
    [ ! -e "$BINDIR/pdftools" ]
}

@test "install --quiet suppresses stdout while still installing" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install -q
    [ "$status" -eq 0 ]
    [ -z "$output" ]
    [ -L "$BINDIR/pdfa4" ]
}

@test "install prints sudo ln -sf hint when BINDIR is not writable" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    local ro_bin="$WORK/ro-bin"
    mkdir -p "$ro_bin"
    chmod 555 "$ro_bin"

    run "$SUITE_CLONE/pdftools" install --bin-dir "$ro_bin" pdfa4
    chmod 755 "$ro_bin"

    [ "$status" -eq 1 ]
    [[ "$output" == *"sudo ln -sf"* ]]
    [[ "$output" == *"$ro_bin/pdfa4"* ]]
}

@test "install.sh wrapper delegates to pdftools install and honors PREFIX" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    unset PDFTOOLS_BIN_DIR
    PREFIX="$WORK/custom-prefix" run bash "$SUITE_CLONE/install.sh"
    [ "$status" -eq 0 ]
    [ -L "$WORK/custom-prefix/bin/pdfa4" ]
    [ -L "$WORK/custom-prefix/bin/pdftools" ]
}

# --- update -------------------------------------------------------------------

@test "update pinned mode pulls suite VERSIONS and checks out bumped tag" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]
    [ "$(git -C "$REPOS/pdfa4" describe --tags --exact-match HEAD)" = "v1.1.0" ]

    # Release v1.2.0 of pdfa4 and bump VERSIONS in suite remote
    push_tool_commit pdfa4 "release v1.2.0" v1.2.0
    local bump="$WORK/bump-suite"
    git clone --quiet "$REMOTES/pdftools.git" "$bump"
    printf 'pdfa4=v1.2.0\n' > "$bump/VERSIONS"
    git -C "$bump" add VERSIONS
    git -C "$bump" commit --quiet -m "bump pdfa4 to v1.2.0"
    git -C "$bump" push --quiet origin master
    rm -rf "$bump"

    run "$SUITE_CLONE/pdftools" update
    [ "$status" -eq 0 ]
    [ "$(git -C "$REPOS/pdfa4" describe --tags --exact-match HEAD)" = "v1.2.0" ]
}

@test "update re-execs newly pulled pdftools immediately so new hooks run on first update" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --no-completions
    [ "$status" -eq 0 ]

    # Push an updated pdftools script that echoes a marker inside the re-execed post-update path
    local bump="$WORK/bump-reexec"
    git clone --quiet "$REMOTES/pdftools.git" "$bump"
    python3 -c '
p = open("'"$bump"'/pdftools").read()
old = "        install_completions 0\n        return 0"
new = "        say \"REEXEC_POST_UPDATE_HOOK\"\n        install_completions 0\n        return 0"
assert old in p, "anchor not found"
open("'"$bump"'/pdftools", "w").write(p.replace(old, new, 1))
'
    git -C "$bump" add pdftools
    git -C "$bump" commit --quiet -m "add post-update hook marker"
    git -C "$bump" push --quiet origin master
    rm -rf "$bump"

    run "$SUITE_CLONE/pdftools" update
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdftools: updated"* ]]
    [[ "$output" == *"REEXEC_POST_UPDATE_HOOK"* ]]
    [ -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ -f "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]
}

@test "update --head switches detached tag to default branch and fast-forwards" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install pdfa4
    [ "$status" -eq 0 ]

    push_tool_commit pdfa4 "post-tag commit" "" master

    run "$SUITE_CLONE/pdftools" update --head --no-self
    [ "$status" -eq 0 ]
    [ "$(git -C "$REPOS/pdfa4" symbolic-ref --short HEAD)" = "master" ]
    grep -q "post-tag commit" "$REPOS/pdfa4/pdfa4"
}

@test "update --head skips dirty repo with warning and exits 1" {
    make_tool_remote pdfclean ""
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --head pdfclean
    [ "$status" -eq 0 ]

    echo "# local edit" >> "$REPOS/pdfclean/pdfclean"

    run "$SUITE_CLONE/pdftools" update --head pdfclean
    [ "$status" -eq 1 ]
    [[ "$output" == *"working tree has local changes"* ]]
}

@test "update --head skips custom feature branch with warning and exits 1" {
    make_tool_remote pdfclean ""
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install --head pdfclean
    [ "$status" -eq 0 ]

    git -C "$REPOS/pdfclean" checkout --quiet -b feat/wip

    run "$SUITE_CLONE/pdftools" update --head pdfclean
    [ "$status" -eq 1 ]
    [[ "$output" == *"not default branch"* ]]
    [ "$(git -C "$REPOS/pdfclean" symbolic-ref --short HEAD)" = "feat/wip" ]
}

# --- uninstall ----------------------------------------------------------------

@test "uninstall requires tool names or --all" {
    run "$PDFTOOLS_BIN" uninstall
    [ "$status" -eq 1 ]
    [[ "$output" == *"requires tool name(s) or --all"* ]]
}

@test "uninstall removes managed symlink but keeps repo and refuses unmanaged files" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]
    [ -L "$BINDIR/pdfa4" ]

    # Place an unmanaged regular file at BINDIR/pdflogo
    echo "custom" > "$BINDIR/pdflogo"

    run "$SUITE_CLONE/pdftools" uninstall pdfa4
    [ "$status" -eq 0 ]
    [ ! -e "$BINDIR/pdfa4" ]
    [ -d "$REPOS/pdfa4" ]

    run "$SUITE_CLONE/pdftools" uninstall pdflogo
    [ "$status" -eq 1 ]
    [ -f "$BINDIR/pdflogo" ]
    [[ "$output" == *"not a symlink"* ]]
}

@test "uninstall --all removes all suite symlinks including pdftools" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]

    run "$SUITE_CLONE/pdftools" uninstall --all
    [ "$status" -eq 0 ]
    [ ! -e "$BINDIR/pdfa4" ]
    [ ! -e "$BINDIR/pdftools" ]
}

# --- status / list ------------------------------------------------------------

@test "status and list alias report pins, refs, dirty state, and link state" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]

    echo "dirty" >> "$REPOS/pdfa4/pdfa4"

    run "$SUITE_CLONE/pdftools" status
    [ "$status" -eq 0 ]
    [[ "$output" == *"TOOL"* ]]
    [[ "$output" == *"pdfa4"* ]]
    [[ "$output" == *"v1.1.0"* ]]
    [[ "$output" == *"dirty"* ]]
    [[ "$output" == *"linked"* ]]
    [[ "$output" == *"not cloned"* ]]

    run "$SUITE_CLONE/pdftools" list pdfa4
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdfa4"* ]]
    [[ "$output" != *"pdflogo"* ]]
}

# --- doctor -------------------------------------------------------------------

@test "doctor passes when core, symlinks, and tool deps are healthy" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]

    # Mock cpdf in BINDIR and put BINDIR on PATH
    printf '#!/usr/bin/env bash\necho "cpdf 2.9"\n' > "$BINDIR/cpdf"
    chmod +x "$BINDIR/cpdf"

    PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdfa4: cpdf"* ]]
    [[ "$output" == *"0 failures"* ]]
}

@test "doctor fails when required dependency is missing or symlink is broken" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]

    # Break symlink and construct a PATH without cpdf
    ln -sf "$REPOS/pdfa4/does-not-exist" "$BINDIR/pdfa4"
    local clean_path="$WORK/clean-path"
    mkdir -p "$clean_path"
    ln -sf "$(command -v git)" "$clean_path/git"
    ln -sf "$(command -v bash)" "$clean_path/bash"

    PATH="$clean_path:$BINDIR" run "$SUITE_CLONE/pdftools" doctor pdfa4
    [ "$status" -eq 1 ]
    [[ "$output" == *"[FAIL]"* ]]
    [[ "$output" == *"broken symlink"* ]]
    [[ "$output" == *"cpdf not found"* ]]
}

@test "doctor checks pdflogo default logo configuration" {
    make_tool_remote pdflogo v1.2.0
    setup_isolated_suite 'pdflogo=v1.2.0'

    run "$SUITE_CLONE/pdftools" install pdflogo
    [ "$status" -eq 0 ]

    printf '#!/usr/bin/env bash\necho "cpdf 2.9"\n' > "$BINDIR/cpdf"
    chmod +x "$BINDIR/cpdf"

    local xdg="$WORK/xdg-doc"
    mkdir -p "$xdg"
    unset PDFLOGO_LOGO || true

    XDG_CONFIG_HOME="$xdg" PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdflogo
    [ "$status" -eq 0 ]
    [[ "$output" == *"[warn] pdflogo: no default logo configured"* ]]

    mkdir -p "$xdg/pdflogo"
    printf '%%PDF-1.4\n' > "$xdg/pdflogo/default.pdf"

    XDG_CONFIG_HOME="$xdg" PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdflogo
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdflogo: default logo configured"* ]]
}

@test "doctor checks pdfocr venv and optional pymupdf, pdftotext, and imgcrush" {
    make_tool_remote pdfocr v1.6.0
    setup_isolated_suite 'pdfocr=v1.6.0'

    run "$SUITE_CLONE/pdftools" install pdfocr
    [ "$status" -eq 0 ]

    local clean_path="$WORK/clean-path-ocr"
    mkdir -p "$clean_path"
    for cmd in git bash env dirname readlink realpath; do
        if command -v "$cmd" >/dev/null 2>&1; then
            ln -sf "$(command -v "$cmd")" "$clean_path/$cmd"
        fi
    done

    # Stub .venv python3: requests + dotenv present, pymupdf absent
    mkdir -p "$REPOS/pdfocr/.venv/bin"
    cat > "$REPOS/pdfocr/.venv/bin/python3" <<'EOF'
#!/usr/bin/env bash
case "$*" in
    *"import requests, dotenv"*) exit 0 ;;
    *) exit 1 ;;
esac
EOF
    chmod +x "$REPOS/pdfocr/.venv/bin/python3"

    PATH="$clean_path:$BINDIR" run "$SUITE_CLONE/pdftools" doctor pdfocr
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdfocr: .venv ready (requests + python-dotenv)"* ]]
    [[ "$output" == *"[warn] pdfocr: optional pymupdf not installed"* ]]
    [[ "$output" == *"[warn] pdfocr: pdftotext not found"* ]]
    [[ "$output" == *"[warn] pdfocr: imgcrush not found"* ]]
    [[ "$output" == *"0 failures"* ]]

    # Now make pymupdf, pdftotext, and imgcrush available
    cat > "$REPOS/pdfocr/.venv/bin/python3" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
    chmod +x "$REPOS/pdfocr/.venv/bin/python3"
    printf '#!/usr/bin/env bash\nexit 0\n' > "$BINDIR/pdftotext"
    printf '#!/usr/bin/env bash\nexit 0\n' > "$BINDIR/imgcrush"
    chmod +x "$BINDIR/pdftotext" "$BINDIR/imgcrush"

    PATH="$clean_path:$BINDIR" run "$SUITE_CLONE/pdftools" doctor pdfocr
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdfocr: .venv ready (requests + python-dotenv)"* ]]
    [[ "$output" == *"[ok]   pdfocr: pymupdf ready (-b digital / -p digital)"* ]]
    [[ "$output" == *"[ok]   pdfocr: pdftotext"* ]]
    [[ "$output" == *"[ok]   pdfocr: imgcrush"* ]]
    [[ "$output" == *"0 failures"* ]]
}

@test "doctor detects vendored lib/pdftools-globs.sh sync and drift" {
    make_tool_remote pdfa4 v1.1.1
    setup_isolated_suite 'pdfa4=v1.1.1'

    # Place canonical lib/pdftools-globs.sh in the isolated suite repo
    mkdir -p "$SUITE_CLONE/lib"
    cp "$BATS_TEST_DIRNAME/../lib/pdftools-globs.sh" "$SUITE_CLONE/lib/pdftools-globs.sh"

    run "$SUITE_CLONE/pdftools" install pdfa4
    [ "$status" -eq 0 ]

    printf '#!/usr/bin/env bash\necho "cpdf 2.9"\n' > "$BINDIR/cpdf"
    chmod +x "$BINDIR/cpdf"

    # Missing vendored helper -> warn
    PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdfa4
    [ "$status" -eq 0 ]
    [[ "$output" == *"[warn] pdfa4: vendored lib/pdftools-globs.sh missing"* ]]

    # Identical copy -> ok
    mkdir -p "$REPOS/pdfa4/lib"
    cp "$SUITE_CLONE/lib/pdftools-globs.sh" "$REPOS/pdfa4/lib/pdftools-globs.sh"
    PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdfa4
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdfa4: lib/pdftools-globs.sh in sync"* ]]

    # Drifted copy -> warn
    echo "# drift" >> "$REPOS/pdfa4/lib/pdftools-globs.sh"
    PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdfa4
    [ "$status" -eq 0 ]
    [[ "$output" == *"[warn] pdfa4: lib/pdftools-globs.sh drifted"* ]]
}

@test "doctor checks mdtopdf rg requirement and optional filters" {
    make_tool_remote mdtopdf v1.0.0
    setup_isolated_suite 'mdtopdf=v1.0.0'

    run "$SUITE_CLONE/pdftools" install mdtopdf
    [ "$status" -eq 0 ]

    local clean_path="$WORK/clean-path-md"
    mkdir -p "$clean_path"
    for cmd in git bash env dirname readlink realpath; do
        if command -v "$cmd" >/dev/null 2>&1; then
            ln -sf "$(command -v "$cmd")" "$clean_path/$cmd"
        fi
    done
    for cmd in pandoc yq exiftool; do
        printf '#!/usr/bin/env bash\nexit 0\n' > "$BINDIR/$cmd"
        chmod +x "$BINDIR/$cmd"
    done

    PATH="$clean_path:$BINDIR" run "$SUITE_CLONE/pdftools" doctor mdtopdf
    [ "$status" -eq 1 ]
    [[ "$output" == *"[FAIL] mdtopdf: rg not found"* ]]
    [[ "$output" == *"[warn] mdtopdf: pandoc-numbering not found"* ]]
    [[ "$output" == *"[warn] mdtopdf: pandoc-include not found"* ]]
    [[ "$output" == *"[warn] mdtopdf: tag not found"* ]]

    printf '#!/usr/bin/env bash\nexit 0\n' > "$BINDIR/rg"
    chmod +x "$BINDIR/rg"
    PATH="$clean_path:$BINDIR" run "$SUITE_CLONE/pdftools" doctor mdtopdf
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   mdtopdf: rg"* ]]
    [[ "$output" == *"0 failures"* ]]
}

@test "doctor accepts pdfclean .venv/bin/python3 fallback" {
    make_tool_remote pdfclean v2.0.0
    setup_isolated_suite 'pdfclean=v2.0.0'

    run "$SUITE_CLONE/pdftools" install pdfclean
    [ "$status" -eq 0 ]

    mkdir -p "$REPOS/pdfclean/.venv/bin"
    cat > "$REPOS/pdfclean/.venv/bin/python3" <<'EOF'
#!/usr/bin/env bash
case "$*" in
    *"import pikepdf, PIL"*) exit 0 ;;
    *) exit 1 ;;
esac
EOF
    chmod +x "$REPOS/pdfclean/.venv/bin/python3"

    PATH="$BINDIR:$PATH" run "$SUITE_CLONE/pdftools" doctor pdfclean
    [ "$status" -eq 0 ]
    [[ "$output" == *"[ok]   pdfclean: .venv ready (pikepdf + Pillow)"* ]]
}

# --- test subcommand ----------------------------------------------------------

@test "test runs tool test suites and reports pass/fail/skip accurately" {
    local mk_pass=$'test:\n\t@echo "all good"'
    local mk_fail=$'test:\n\t@echo "boom" && exit 1'
    make_tool_remote pdfa4 v1.1.0 master "$mk_pass"
    make_tool_remote pdfstamp "" master "$mk_fail"
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install pdfa4
    [ "$status" -eq 0 ]
    run "$SUITE_CLONE/pdftools" install --head pdfstamp
    [ "$status" -eq 0 ]

    run "$SUITE_CLONE/pdftools" test pdfa4 pdflogo
    [ "$status" -eq 0 ]
    [[ "$output" == *"PASS  pdfa4"* ]]
    [[ "$output" == *"SKIP  pdflogo"* ]]

    run "$SUITE_CLONE/pdftools" test pdfa4 pdfstamp
    [ "$status" -eq 1 ]
    [[ "$output" == *"PASS  pdfa4"* ]]
    [[ "$output" == *"pdfstamp: FAIL"* ]]
    [[ "$output" == *"1 failed"* ]]
}

# --- completion ---------------------------------------------------------------

@test "completion zsh outputs valid zsh completion with commands and tools" {
    run "$PDFTOOLS_BIN" completion zsh
    [ "$status" -eq 0 ]
    [[ "$output" == *"#compdef pdftools"* ]]
    [[ "$output" == *"_pdftools()"* ]]
    [[ "$output" == *"compdef _pdftools pdftools"* ]]
    [[ "$output" == *"pdfclean"* ]]
    [[ "$output" == *"pdfopen"* ]]
    [[ "$output" == *"--no-completions"* ]]
    [[ "$output" == *"completion:Print shell completion script"* ]]
}

@test "completion bash outputs valid bash syntax and completes commands and tools" {
    run "$PDFTOOLS_BIN" completion bash
    [ "$status" -eq 0 ]
    [[ "$output" == *"_pdftools_complete()"* ]]
    [[ "$output" == *"complete -F _pdftools_complete pdftools"* ]]

    # Syntax check generated bash completion script
    run bash -c '"$1" completion bash | bash -n' _ "$PDFTOOLS_BIN"
    [ "$status" -eq 0 ]

    # Functional test of _pdftools_complete for subcommands, flags, shells, and tools
    run bash -c '
        eval "$("$1" completion bash)"
        COMP_WORDS=(pdftools in)
        COMP_CWORD=1
        _pdftools_complete
        echo "cmd:${COMPREPLY[*]}"

        COMP_WORDS=(pdftools install pdfc)
        COMP_CWORD=2
        _pdftools_complete
        echo "tool:${COMPREPLY[*]}"

        COMP_WORDS=(pdftools install --hea)
        COMP_CWORD=2
        _pdftools_complete
        echo "flag:${COMPREPLY[*]}"

        COMP_WORDS=(pdftools completion z)
        COMP_CWORD=2
        _pdftools_complete
        echo "shell:${COMPREPLY[*]}"
    ' _ "$PDFTOOLS_BIN"
    [ "$status" -eq 0 ]
    [[ "$output" == *"cmd:install"* ]]
    [[ "$output" == *"tool:pdfclean"* ]]
    [[ "$output" == *"flag:--head"* ]]
    [[ "$output" == *"shell:zsh"* ]]
}

@test "completion rejects missing or unsupported actions" {
    run "$PDFTOOLS_BIN" completion
    [ "$status" -eq 1 ]
    [[ "$output" == *"pdftools: completion requires an argument"* ]]

    run "$PDFTOOLS_BIN" completion fish
    [ "$status" -eq 1 ]
    [[ "$output" == *"pdftools: unsupported completion action 'fish'"* ]]

    run "$PDFTOOLS_BIN" help completion
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: pdftools completion <zsh|bash|install|uninstall>"* ]]
}

@test "install writes autoload completions by default and respects --no-completions and --dry-run" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    # --dry-run previews without writing
    run "$SUITE_CLONE/pdftools" install --dry-run
    [ "$status" -eq 0 ]
    [ ! -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ ! -f "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]

    # --no-completions skips writing completion files
    run "$SUITE_CLONE/pdftools" install --no-completions
    [ "$status" -eq 0 ]
    [ ! -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ ! -f "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]

    # default install writes both zsh and bash completion files
    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]
    [ -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ -f "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]
    grep -q '^#compdef pdftools$' "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools"
    grep -q '^# bash completion for pdftools$' "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools"
}

@test "completion install/uninstall and uninstall --all manage completion files cleanly" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" completion install
    [ "$status" -eq 0 ]
    [ -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ -f "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]

    run "$SUITE_CLONE/pdftools" completion uninstall
    [ "$status" -eq 0 ]
    [ ! -e "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ ! -e "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]

    # Does not delete unrelated files without pdftools header
    mkdir -p "$PDFTOOLS_ZSH_COMPLETION_DIR"
    echo "# custom file" > "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools"
    run "$SUITE_CLONE/pdftools" completion uninstall
    [ "$status" -eq 0 ]
    [ -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]

    # Re-install via pdftools install and verify uninstall --all cleans them up
    rm -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools"
    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]
    [ -f "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]

    run "$SUITE_CLONE/pdftools" uninstall --all
    [ "$status" -eq 0 ]
    [ ! -e "$PDFTOOLS_ZSH_COMPLETION_DIR/_pdftools" ]
    [ ! -e "$PDFTOOLS_BASH_COMPLETION_DIR/pdftools" ]
}

# --- symlink invocation -------------------------------------------------------

@test "invoking pdftools through BINDIR symlink resolves suite repo correctly" {
    make_tool_remote pdfa4 v1.1.0
    setup_isolated_suite 'pdfa4=v1.1.0'

    run "$SUITE_CLONE/pdftools" install
    [ "$status" -eq 0 ]

    run "$BINDIR/pdftools" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdftools "* ]]

    run "$BINDIR/pdftools" status pdfa4
    [ "$status" -eq 0 ]
    [[ "$output" == *"v1.1.0"* ]]
}
