-module(reef_schema_ffi).
-export([regex_match/2]).

%% Whole-string regex match: returns true when Subject matches Pattern.
%% Patterns from the FHIR primitive spec are already anchored with ^...$.
regex_match(Pattern, Subject) ->
    case re:run(Subject, Pattern, [unicode, {capture, none}]) of
        match -> true;
        nomatch -> false
    end.
