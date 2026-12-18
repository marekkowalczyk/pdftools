#!/usr/bin/env bats

HELPER="$BATS_TEST_DIRNAME/../pdftools-globs.sh"

setup() {
    cd "$BATS_TEST_TMPDIR"
    # shellcheck source=/dev/null
    source "$HELPER"
    TOOL_NAME=testtool
}

make_pdf() {
    local name="${1:-test.pdf}"
    mkdir -p "$(dirname "$name")"
    printf '%%PDF-1.4\ntest\n' > "$name"
}

@test "literal PDF path is kept" {
    make_pdf a.pdf
    files=(a.pdf)
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 1 ]]
    [[ "${files[0]}" == a.pdf ]]
}

@test "literal missing path is skipped" {
    files=(missing.pdf)
    pdftools_expand_args files || true
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 1 ]]
    [[ "${#files[@]}" -eq 0 ]]
}

@test "literal non-PDF is skipped" {
    echo hi > note.txt
    files=(note.txt)
    pdftools_expand_args files || true
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 1 ]]
    [[ "${#files[@]}" -eq 0 ]]
}

@test "expands quoted *.pdf" {
    make_pdf a.pdf
    make_pdf b.pdf
    echo x > c.txt
    files=('*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
}

@test "empty glob warns and skips" {
    files=('*.pdf')
    run bash -c '
        source "$1"
        TOOL_NAME=testtool
        files=("*.pdf")
        pdftools_expand_args files
        rc=$?
        echo "STATUS=$PDFTOOLS_EXPAND_STATUS"
        echo "COUNT=${#files[@]}"
        exit "$rc"
    ' _ "$HELPER"
    [[ "$status" -eq 1 ]]
    [[ "$output" == *"matched no files"* ]]
    [[ "$output" == *"STATUS=1"* ]]
    [[ "$output" == *"COUNT=0"* ]]
}

@test "expands ** recursively" {
    make_pdf top.pdf
    make_pdf sub/nested.pdf
    files=('**/*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
}

@test "glob non-PDF matches are skipped" {
    make_pdf a.pdf
    echo x > a.txt
    files=('a.*')
    pdftools_expand_args files || true
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 1 ]]
    [[ "${#files[@]}" -eq 1 ]]
    [[ "${files[0]}" == a.pdf ]]
}

@test "deduplicates paths" {
    make_pdf a.pdf
    files=(a.pdf a.pdf)
    pdftools_expand_args files || true
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 1 ]]
    [[ "${#files[@]}" -eq 1 ]]
}

@test "accepts .PDF extension" {
    make_pdf Report.PDF
    files=(Report.PDF)
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 1 ]]
}

@test "warns on stderr for empty glob" {
    files=('no-such-*.pdf')
    run bash -c '
        source "$1"
        TOOL_NAME=testtool
        cd "$2"
        files=("no-such-*.pdf")
        pdftools_expand_args files
    ' _ "$HELPER" "$BATS_TEST_TMPDIR"
    [[ "$status" -eq 1 ]]
    [[ "$output" == *"matched no files"* ]]
}

@test "expands quoted glob containing spaces without word splitting" {
    make_pdf "unrelated.pdf"
    make_pdf "my docs/file 1.pdf"
    make_pdf "my docs/file 2.pdf"
    files=('my docs/*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
    [[ "${files[0]}" == "my docs/file 1.pdf" ]]
    [[ "${files[1]}" == "my docs/file 2.pdf" ]]
}

@test "expands glob with space before wildcard without matching cwd" {
    make_pdf "unrelated.pdf"
    make_pdf "report 1.pdf"
    make_pdf "report 2.pdf"
    files=('report *.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
    [[ "${files[0]}" == "report 1.pdf" ]]
    [[ "${files[1]}" == "report 2.pdf" ]]
}

@test "expands multi-level a/b/**/*.pdf recursively" {
    make_pdf "a/b/top.pdf"
    make_pdf "a/b/c/deep.pdf"
    make_pdf "a/other.pdf"
    files=('a/b/**/*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
    [[ "${files[0]}" == "a/b/c/deep.pdf" ]]
    [[ "${files[1]}" == "a/b/top.pdf" ]]
}

@test "expands a/b/**/sub/*.pdf with nested suffix path" {
    make_pdf "a/b/sub/one.pdf"
    make_pdf "a/b/c/sub/two.pdf"
    make_pdf "a/b/other/three.pdf"
    files=('a/b/**/sub/*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
    [[ "${files[0]}" == "a/b/c/sub/two.pdf" ]]
    [[ "${files[1]}" == "a/b/sub/one.pdf" ]]
}

@test "accepts literal filenames containing glob metacharacters" {
    make_pdf "report [final].pdf"
    make_pdf "why?.pdf"
    files=('report [final].pdf' 'why?.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 2 ]]
    [[ "${files[0]}" == "report [final].pdf" ]]
    [[ "${files[1]}" == "why?.pdf" ]]
}

@test "deduplicates ./a.pdf and a.pdf" {
    make_pdf a.pdf
    files=(a.pdf ./a.pdf)
    run bash -c '
        source "$1"
        TOOL_NAME=testtool
        files=(a.pdf ./a.pdf)
        pdftools_expand_args files
        rc=$?
        echo "COUNT=${#files[@]}"
        exit "$rc"
    ' _ "$HELPER"
    [[ "$status" -eq 1 ]]
    [[ "$output" == *"more than once"* ]]
    [[ "$output" == *"COUNT=1"* ]]
}

@test "handles 120 unique PDFs cleanly and preserves order" {
    local i
    for i in $(seq -w 1 120); do
        make_pdf "doc-${i}.pdf"
    done
    files=('doc-*.pdf')
    pdftools_expand_args files
    [[ "$PDFTOOLS_EXPAND_STATUS" -eq 0 ]]
    [[ "${#files[@]}" -eq 120 ]]
    [[ "${files[0]}" == "doc-001.pdf" ]]
    [[ "${files[119]}" == "doc-120.pdf" ]]
}
