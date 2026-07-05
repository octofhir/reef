-module(fhirpath_ffi).
-export([
    regex_match/2,
    regex_match_full/2,
    regex_replace/3,
    math_ln/1,
    math_log/2,
    math_exp/1
]).

%% FHIRPath matches(regex): true if the subject matches the (unanchored) regex.
regex_match(Subject, Pattern) ->
    case re:run(Subject, Pattern, [unicode]) of
        {match, _} -> true;
        nomatch -> false;
        {error, _} -> false
    end.

%% matchesFull(regex): the regex must match the whole subject.
regex_match_full(Subject, Pattern) ->
    Anchored = <<"^(?:", Pattern/binary, ")$">>,
    regex_match(Subject, Anchored).

%% replaceMatches(regex, substitution): replace all matches.
regex_replace(Subject, Pattern, Replacement) ->
    try
        re:replace(Subject, Pattern, Replacement, [global, unicode, {return, binary}])
    catch
        _:_ -> Subject
    end.

%% Natural log; {ok, Float} | {error, nil} for non-positive input.
math_ln(X) when is_number(X), X > 0 -> {ok, math:log(X)};
math_ln(_) -> {error, nil}.

%% log(X) base Base.
math_log(X, Base) when is_number(X), is_number(Base), X > 0, Base > 0, Base =/= 1 ->
    {ok, math:log(X) / math:log(Base)};
math_log(_, _) -> {error, nil}.

math_exp(X) when is_number(X) -> {ok, math:exp(X)};
math_exp(_) -> {error, nil}.
