# run.sh NAME MODE ENV... -- APP ARGS: runs scion.exe under a timeout and keeps the log
name=$1 mode=$2; shift 2
mkdir -p logs
env DIAG=$mode SCION_PLUGINS="$PWD/diag.dylib" SCION_TEST_GUI=60 "$@" > logs/$name.log 2>&1
echo "== $name exit $?"
grep -a -E '\[diag\]|APP OK|exception|signal|exception|pc |SIG|busy samples|\[prof\]' logs/$name.log | head -60
echo "-- tail"; tail -15 logs/$name.log
