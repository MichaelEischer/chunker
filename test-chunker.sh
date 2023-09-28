#!/bin/bash

set -e
# git log --pretty=oneline | head -n 3 | tac | cut -f 1 -d ' ' | tr "\n" " " 
commits=(db20dabc1bbeee68a21930061a3617d31fed1f29 fb6a825beb8372848096eb59bc6a1afe70fdb805 75abdf6591e4436e89e82de9eadaa012cfe64b2d)
test_package=.
bench_pattern="BenchmarkChunker"
repetitions=10
benchtime=20s

#######################
# do not modify below #
#######################

curbranch="$(git branch --show-current)"
revert_branch () {
	git checkout "$curbranch" >/dev/null
}
trap revert_branch EXIT

pwd="$(pwd)"
test_name="$(basename "${test_package}").test"
# nice test_name if test_package == "."
if [[ "$test_name" = "..test" ]]; then
	test_name="$(basename "$pwd").test"
fi
ctr=1

printf "Building binaries"
for i in "${commits[@]}"; do
	printf " %d" $ctr
	git checkout -f "$i" >/dev/null 2>&1
	go test -c "${test_package}"
	mv "${test_name}" "${test_name}-$ctr"
	#rm -f res-$ctr || true
	((ctr+=1))
done
printf "\n"
revert_branch
trap - EXIT

for k in $(seq 1 $repetitions); do
	echo "Iteration ${k}"
	printf "Step"
	ctr=1
	for i in "${commits[@]}"; do
		printf " %d" $ctr
		(cd "${test_package}" && "${pwd}/${test_name}-${ctr}" -test.bench "$bench_pattern" -test.benchtime "$benchtime") >> res-$ctr
		((ctr+=1))
	done
	printf "\n"
done
