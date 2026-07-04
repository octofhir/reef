-module(fhirpath_ffi).
-export([regex_match/2]).

%% FHIRPath matches(regex): true if the subject matches the (unanchored) regex.
regex_match(Subject, Pattern) ->
    case re:run(Subject, Pattern, [unicode]) of
        {match, _} -> true;
        nomatch -> false;
        {error, _} -> false
    end.
