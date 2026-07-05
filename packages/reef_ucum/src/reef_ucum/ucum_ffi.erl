-module(ucum_ffi).
-export([
    ln/1, log10/1, log2/1, exp/1, tan/1, atan/1, pow/2, now_us/0,
    cache_get/0, cache_put/1
]).

%% Cache the built registry so reef_ucum:new() is O(1) after the first call.
cache_get() ->
    case persistent_term:get(reef_ucum_registry, undefined) of
        undefined -> {error, nil};
        Reg -> {ok, Reg}
    end.

cache_put(Reg) ->
    persistent_term:put(reef_ucum_registry, Reg),
    nil.

%% Monotonic time in microseconds, for benchmarks.
now_us() -> erlang:monotonic_time(microsecond).

ln(X) -> math:log(X).
log10(X) -> math:log10(X).
log2(X) -> math:log2(X).
exp(X) -> math:exp(X).
tan(X) -> math:tan(X).
atan(X) -> math:atan(X).
pow(B, E) -> math:pow(B, E).
