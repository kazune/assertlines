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

@test "eq, lt, and le stop after rejecting an infinite stream" {
	local comparison
	for comparison in 'eq 2' 'lt 3' 'le 2'; do
		# The producer can report a broken pipe after assertlines exits.
		run --separate-stderr bash -c '
			while printf "%s\n" line; do
				sleep 0.1
			done 2>/dev/null | timeout --kill-after=1 5 "$@"
		' bash "$assertlines" "${comparison% *}" "${comparison#* }"
		[ "$status" -eq 1 ]
		[ "$output" = $'line\nline' ]
		[ -n "$stderr" ]
	done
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
	: >"$input"
	assert_result 0 '' eq 0
	assert_result 1 '' ne 0
	assert_result 1 '' lt 0
	assert_result 0 '' le 0
	assert_result 1 '' gt 0
	assert_result 0 '' ge 0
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

@test "--help prints usage on stdout and exits 0" {
	local usage
	usage=$(
		cat <<'EOF'
Usage: assertlines OP N
       assertlines --help
       assertlines --version

OP: eq, ne, lt, le, gt, ge
EOF
	)
	assert_result 0 "$usage" --help
}

@test "--version prints the version on stdout and exits 0" {
	assert_result 0 'assertlines 0.2.0-dev' --version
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
