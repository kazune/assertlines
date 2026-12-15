setup() {
    bats_require_minimum_version 1.5.0
    assertlines="$BATS_TEST_DIRNAME/../assertlines"
    input="$BATS_TEST_TMPDIR/input"
    printf '%s\n' first second third > "$input"
    two_lines=$'first\nsecond'
    three_lines=$'first\nsecond\nthird'
}

assert_result() {
    local expected_status=$1 expected_output=$2
    shift 2
    run --separate-stderr "$assertlines" "$@" < "$input"
    [ "$status" -eq "$expected_status" ]
    [ "$output" = "$expected_output" ]
    [ -z "$stderr" ]
}

@test "eq accepts an exact count and rejects too few or too many lines" {
    assert_result 0 "$three_lines" eq 3
    assert_result 1 "$three_lines" eq 4
    assert_result 1 "$two_lines" eq 2
}

@test "ne rejects an exact count and accepts either side of the boundary" {
    assert_result 1 "$three_lines" ne 3
    assert_result 0 "$three_lines" ne 4
    assert_result 0 "$three_lines" ne 2
}

@test "lt stops before printing the line that reaches the threshold" {
    assert_result 0 "$three_lines" lt 4
    assert_result 1 "$two_lines" lt 3
    assert_result 1 first lt 2
}

@test "le stops before printing the line that exceeds the threshold" {
    assert_result 0 "$three_lines" le 4
    assert_result 0 "$three_lines" le 3
    assert_result 1 "$two_lines" le 2
}

@test "gt requires strictly more lines than the threshold" {
    assert_result 0 "$three_lines" gt 2
    assert_result 1 "$three_lines" gt 3
    assert_result 1 "$three_lines" gt 4
}

@test "ge accepts the threshold and higher line counts" {
    assert_result 0 "$three_lines" ge 2
    assert_result 0 "$three_lines" ge 3
    assert_result 1 "$three_lines" ge 4
}

@test "empty input has zero lines" {
    : > "$input"
    assert_result 0 '' eq 0
    assert_result 1 '' ne 0
    assert_result 1 '' lt 0
    assert_result 0 '' le 0
    assert_result 1 '' gt 0
    assert_result 0 '' ge 0
}

assert_usage_error() {
    run --separate-stderr "$assertlines" "$@" < "$input"
    [ "$status" -eq 2 ]
    [ -z "$output" ]
    [[ "$stderr" == Usage:* ]]
}

@test "invalid arguments report usage on stderr and exit 2" {
    assert_usage_error
    assert_usage_error eq
    assert_usage_error eq 3 extra
    assert_usage_error other 3
    assert_usage_error eq ''
    assert_usage_error eq -1
    assert_usage_error eq 1.5
}

@test "lt accepts two lines below a threshold of 10^400" {
    local threshold
    printf -v threshold '1%0400d' 0
    printf '%s\n' first second > "$input"
    assert_result 0 "$two_lines" lt "$threshold"
}

@test "gt rejects two lines below a threshold of 10^400" {
    local threshold
    printf -v threshold '1%0400d' 0
    printf '%s\n' first second > "$input"
    assert_result 1 "$two_lines" gt "$threshold"
}

@test "eq 0 reports an input error when stdin is a directory" {
    run --separate-stderr "$assertlines" eq 0 < "$BATS_TEST_TMPDIR"
    [ "$status" -eq 2 ]
    [ -z "$output" ]
    [ -n "$stderr" ]
}
