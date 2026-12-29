-module(codesnap_raster).
-export([svg_to_png/1]).
-on_load(init/0).

init() ->
    case code:which(?MODULE) of
        Path when is_list(Path) ->
            Ebin = filename:dirname(Path),
            Native = filename:dirname(Ebin),
            Candidates = [
                filename:join(Ebin, "codesnap_raster"),
                filename:join([Native, "priv", "codesnap_raster"])
            ],
            load_first(Candidates);
        _ ->
            {error, {load_failed, "could not locate codesnap_raster beam"}}
    end.

load_first([]) ->
    {error, {load_failed, "codesnap_raster NIF library not found"}};
load_first([Path | Rest]) ->
    case erlang:load_nif(Path, 0) of
        ok ->
            ok;
        {error, _} ->
            load_first(Rest)
    end.

svg_to_png(_Svg) ->
    erlang:nif_error(nif_not_loaded).
