-module(ucum_ffi).
-export([ln/1, log10/1, log2/1, exp/1, tan/1, atan/1, pow/2, now_us/0]).

%% Monotonic time in microseconds, for benchmarks.
now_us() -> erlang:monotonic_time(microsecond).

ln(X) -> math:log(X).
log10(X) -> math:log10(X).
log2(X) -> math:log2(X).
exp(X) -> math:exp(X).
tan(X) -> math:tan(X).
atan(X) -> math:atan(X).
pow(B, E) -> math:pow(B, E).
