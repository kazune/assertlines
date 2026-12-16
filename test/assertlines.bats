setup() {
	bats_require_minimum_version 1.5.0
	assertlines="$BATS_TEST_DIRNAME/../assertlines"
	input="$BATS_TEST_TMPDIR/input"
	printf '%s\n' first second third >"$input"
	two_lines=$'first\nsecond'
	three_lines=$'first\nsecond\nthird'
}

assert_result() {
	local expected_status=$1 expected_output=$2
	shift 2
	run --separate-stderr "$assertlines" "$@" <"$input"
	[ "$status" -eq "$expected_status" ]
	[ "$output" = "$expected_output" ]
	if [ "$expected_status" -eq 1 ]; then
		[ -n "$stderr" ]
	else
		[ -z "$stderr" ]
	fi
}

assert_usage_error() {
	run --separate-stderr "$assertlines" "$@" <"$input"
	[ "$status" -eq 2 ]
	[ -z "$output" ]
	[[ "$stderr" == Usage:* ]]
}

@test "eq accepts an exact count and rejects too few or too many lines" {
	assert_result 0 "$three_lines" -f eq 3
	assert_result 1 "$three_lines" -f eq 4
	assert_result 1 "$two_lines" -f eq 2
}

@test "ne rejects an exact count and accepts either side of the boundary" {
	assert_result 1 "$three_lines" -f ne 3
	assert_result 0 "$three_lines" -f ne 4
	assert_result 0 "$three_lines" -f ne 2
}

@test "lt stops before printing the line that reaches the threshold" {
	assert_result 0 "$three_lines" -f lt 4
	assert_result 1 "$two_lines" -f lt 3
	assert_result 1 first -f lt 2
}

@test "le stops before printing the line that exceeds the threshold" {
	assert_result 0 "$three_lines" -f le 4
	assert_result 0 "$three_lines" -f le 3
	assert_result 1 "$two_lines" -f le 2
}

@test "eq, lt, and le stop after rejecting an infinite stream" {
	local comparison
	for comparison in 'eq 2' 'lt 3' 'le 2'; do
		# The producer can report a broken pipe after assertlines exits.
		run --separate-stderr bash -c '
			yes line 2>/dev/null | timeout --kill-after=1 5 "$@"
		' bash "$assertlines" -f "${comparison% *}" "${comparison#* }"
		[ "$status" -eq 1 ]
		[ "$output" = $'line\nline' ]
		[ -n "$stderr" ]
	done
}

@test "gt requires strictly more lines than the threshold" {
	assert_result 0 "$three_lines" -f gt 2
	assert_result 1 "$three_lines" -f gt 3
	assert_result 1 "$three_lines" -f gt 4
}

@test "ge accepts the threshold and higher line counts" {
	assert_result 0 "$three_lines" -f ge 2
	assert_result 0 "$three_lines" -f ge 3
	assert_result 1 "$three_lines" -f ge 4
}

@test "empty input has zero lines" {
	: >"$input"
	assert_result 0 '' -f eq 0
	assert_result 1 '' -f ne 0
	assert_result 1 '' -f lt 0
	assert_result 0 '' -f le 0
	assert_result 1 '' -f gt 0
	assert_result 0 '' -f ge 0
}

@test "-f lt 0 fails without waiting for input" {
	mkfifo "$BATS_TEST_TMPDIR/idle"
	run --separate-stderr bash -c '
		exec 3<>"$1"
		timeout --kill-after=1 5 "$2" -f lt 00 <&3
	' bash "$BATS_TEST_TMPDIR/idle" "$assertlines"
	[ "$status" -eq 1 ]
	[ -z "$output" ]
	[[ "$stderr" == *'read 0 lines' ]]
}

@test "-k prints all input whether the comparison succeeds or fails" {
	assert_result 0 "$three_lines" -k eq 3
	assert_result 1 "$three_lines" -k eq 2
	assert_result 1 "$three_lines" -k lt 0
	assert_result 1 "$three_lines" -k lt 3
	assert_result 1 "$three_lines" -k le 2
	assert_result 1 "$three_lines" -k ne 3
	assert_result 1 "$three_lines" -k gt 3
	assert_result 1 "$three_lines" -k ge 4
}

@test "invalid arguments report usage on stderr and exit 2" {
	assert_usage_error
	assert_usage_error eq 3
	assert_usage_error -x eq 3
	assert_usage_error -f -k eq 3
	assert_usage_error -f eq
	assert_usage_error -f eq 3 extra
	assert_usage_error -k other 3
	assert_usage_error -f eq ''
	assert_usage_error -k eq -1
	assert_usage_error -f eq 1.5
}

@test "--help prints usage on stdout and exits 0" {
	local usage
	usage=$(
		cat <<'EOF'
Usage: assertlines (-f | -k) OP N
       assertlines --help
       assertlines --version

OP: eq, ne, lt, le, gt, ge
-f: fail-fast
-k: keep-going
EOF
	)
	assert_result 0 "$usage" --help
}

@test "--version prints the version on stdout and exits 0" {
	assert_result 0 'assertlines 0.3.0-dev' --version
}

@test "help and version options require an exact match and exactly one argument" {
	assert_usage_error --hel
	assert_usage_error --versio
	assert_usage_error --help=1
	assert_usage_error --version=1
	assert_usage_error --help 0
	assert_usage_error --version 0
	assert_usage_error --help --version
}
