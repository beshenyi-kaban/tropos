%%% ---------------------------------------------------------------------
%%% tropos_app  --  OTP application callback.
%%% ---------------------------------------------------------------------
-module(tropos_app).
-behaviour(application).

-export([start/2, stop/1, prep_stop/1]).

start(_Type, _Args) ->
    ok = ensure_audit_dir(),
    case tropos_sup:start_link() of
        {ok, Pid} ->
            ok = tropos_router:bootstrap(),
            ok = tropos_gtt:bootstrap(),
            lager:notice("tropos_core started, sup=~p", [Pid]),
            {ok, Pid};
        Other ->
            Other
    end.

prep_stop(State) ->
    %% Politely deactivate ASPs before tearing down listeners.
    catch tropos_m3ua:shutdown_all(),
    State.

stop(_State) ->
    lager:notice("tropos_core stopped"),
    ok.

ensure_audit_dir() ->
    {ok, Path} = application:get_env(tropos_core, audit_log),
    Dir = filename:dirname(Path),
    case filelib:ensure_dir(Path) of
        ok -> ok;
        {error, eexist} -> ok;
        {error, Reason} ->
            lager:warning("audit dir ~s: ~p", [Dir, Reason]),
            ok
    end.
