.PHONY: check lint fmt-check test

check: lint fmt-check test

lint:
	sh -n assertlines
	shellcheck assertlines test/assertlines.bats

fmt-check:
	shfmt -d assertlines test/assertlines.bats

test:
	bats test
