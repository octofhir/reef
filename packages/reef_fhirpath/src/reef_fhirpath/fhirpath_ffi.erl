-module(fhirpath_ffi).
-export([
    regex_match/2,
    regex_match_full/2,
    regex_replace/3,
    math_ln/1,
    math_log/2,
    math_exp/1,
    put_var/2,
    get_var/1,
    clear_vars/0,
    today/0,
    now/0,
    encode/2,
    decode/2,
    now_us/0,
    chars/1,
    char_at/2,
    chars_len/1,
    chars_slice/3
]).

%% Monotonic microsecond clock for benchmarks.
now_us() -> erlang:monotonic_time(microsecond).

%% Grapheme access backed by an Erlang tuple, so the tokenizer indexes by
%% position in O(1) via element/2 instead of walking the UTF-8 binary each
%% peek (which made tokenisation super-linear in the expression length).
chars(Str) ->
    list_to_tuple([unicode:characters_to_binary([G]) || G <- string:to_graphemes(Str)]).

char_at(T, I) when I >= 0, I < tuple_size(T) -> element(I + 1, T);
char_at(_, _) -> <<"">>.

chars_len(T) -> tuple_size(T).

chars_slice(T, Start, Len) ->
    Size = tuple_size(T),
    From = max(0, Start),
    To = min(Size, Start + Len),
    case To > From of
        true -> list_to_binary([element(I + 1, T) || I <- lists:seq(From, To - 1)]);
        false -> <<"">>
    end.

%% encode(String, Encoding) -> {ok, Binary} | {error, nil}
encode(Bin, <<"base64">>) -> {ok, base64:encode(Bin)};
encode(Bin, <<"urlbase64">>) -> {ok, b64_url(base64:encode(Bin))};
encode(Bin, <<"base64url">>) -> {ok, b64_url(base64:encode(Bin))};
encode(Bin, <<"hex">>) -> {ok, binary:encode_hex(Bin, lowercase)};
encode(Bin, <<"urlencode">>) -> {ok, list_to_binary(uri_string:quote(Bin))};
encode(_, _) -> {error, nil}.

%% decode(String, Encoding) -> {ok, Binary} | {error, nil}
decode(Bin, Enc) ->
    try
        case Enc of
            <<"base64">> -> {ok, base64:decode(Bin)};
            <<"urlbase64">> -> {ok, base64:decode(b64_unurl(Bin))};
            <<"base64url">> -> {ok, base64:decode(b64_unurl(Bin))};
            <<"hex">> -> {ok, binary:decode_hex(Bin)};
            <<"urlencode">> -> {ok, list_to_binary(uri_string:unquote(Bin))};
            _ -> {error, nil}
        end
    catch
        _:_ -> {error, nil}
    end.

b64_url(B) ->
    binary:replace(binary:replace(B, <<"+">>, <<"-">>, [global]), <<"/">>, <<"_">>, [global]).

b64_unurl(B) ->
    binary:replace(binary:replace(B, <<"-">>, <<"+">>, [global]), <<"_">>, <<"/">>, [global]).

%% Current date as YYYY-MM-DD.
today() ->
    {{Y, M, D}, _} = calendar:local_time(),
    iolist_to_binary(io_lib:format("~4..0w-~2..0w-~2..0w", [Y, M, D])).

%% Current dateTime as YYYY-MM-DDThh:mm:ss.
now() ->
    {{Y, M, D}, {H, Mi, S}} = calendar:local_time(),
    iolist_to_binary(
        io_lib:format("~4..0w-~2..0w-~2..0wT~2..0w:~2..0w:~2..0w", [Y, M, D, H, Mi, S])
    ).

%% Variables set by defineVariable, scoped to a single evaluation. Stored in the
%% process dictionary since evaluation is synchronous and single-process; cleared
%% at the start of each top-level evaluation.
put_var(Name, Value) ->
    put({fhirpath_var, Name}, Value),
    nil.

get_var(Name) ->
    case get({fhirpath_var, Name}) of
        undefined -> {error, nil};
        Value -> {ok, Value}
    end.

clear_vars() ->
    lists:foreach(
        fun
            ({{fhirpath_var, _} = K, _}) -> erase(K);
            (_) -> ok
        end,
        get()
    ),
    nil.

%% FHIRPath matches(regex): true if the subject matches the (unanchored) regex.
%% FHIRPath uses single-line mode, so `.` also matches newlines (dotall).
regex_match(Subject, Pattern) ->
    case re:run(Subject, Pattern, [unicode, dotall]) of
        {match, _} -> true;
        nomatch -> false;
        {error, _} -> false
    end.

%% matchesFull(regex): the regex must match the whole subject.
regex_match_full(Subject, Pattern) ->
    Anchored = <<"^(?:", Pattern/binary, ")$">>,
    regex_match(Subject, Anchored).

%% replaceMatches(regex, substitution): replace all matches. An empty pattern
%% is a no-op in FHIRPath (rather than inserting between every character).
regex_replace(_Subject, <<>>, _Replacement) -> _Subject;
regex_replace(Subject, Pattern, Replacement) ->
    try
        re:replace(Subject, Pattern, Replacement, [global, unicode, dotall, {return, binary}])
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
