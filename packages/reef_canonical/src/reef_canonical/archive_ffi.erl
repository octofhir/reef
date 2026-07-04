-module(archive_ffi).
-export([gunzip/1, untar_memory/1, home_dir/0]).

%% Decompress a gzip binary. Returns {ok, Binary} | {error, Reason}.
gunzip(Bin) ->
    try
        {ok, zlib:gunzip(Bin)}
    catch
        _:_ -> {error, <<"gunzip failed: not a valid gzip stream">>}
    end.

%% Extract a tar binary entirely in memory.
%% Returns {ok, [{Name :: binary(), Data :: binary()}]} | {error, Reason}.
untar_memory(TarBin) ->
    case erl_tar:extract({binary, TarBin}, [memory]) of
        {ok, Files} ->
            Converted = lists:map(
                fun({Name, Data}) -> {unicode:characters_to_binary(Name), Data} end,
                Files
            ),
            {ok, Converted};
        ok ->
            {ok, []};
        {error, Reason} ->
            {error, iolist_to_binary(io_lib:format("~p", [Reason]))}
    end.

%% Best-effort user home directory.
home_dir() ->
    case os:getenv("HOME") of
        false -> <<".">>;
        Path -> unicode:characters_to_binary(Path)
    end.
