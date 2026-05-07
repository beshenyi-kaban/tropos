%%% ---------------------------------------------------------------------
%%% tropos_sup  --  top-level supervisor.
%%%
%%% Children:
%%%   - tropos_metrics      : counter aggregator (transient)
%%%   - tropos_audit        : audit log writer
%%%   - tropos_gtt          : ETS-backed GTT store
%%%   - tropos_router       : AS / routing-key matcher
%%%   - tropos_m3ua_sup     : M3UA peer FSMs (one per association)
%%%   - tropos_sctp         : SCTP listener
%%%   - tropos_tcap_sup     : TCAP transaction processes
%%% ---------------------------------------------------------------------
-module(tropos_sup).
-behaviour(supervisor).

-export([start_link/0]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    %% one_for_all so that a router crash forces reload of GTT and
    %% transaction tables, keeping the gateway internally consistent.
    SupFlags = #{strategy  => one_for_all,
                 intensity => 10,
                 period    => 60},

    Children = [
        child(tropos_metrics,   worker),
        child(tropos_audit,     worker),
        child(tropos_gtt,       worker),
        child(tropos_router,    worker),
        child(tropos_tcap_sup,  supervisor),
        child(tropos_m3ua_sup,  supervisor),
        child(tropos_sctp,      worker)
    ],
    {ok, {SupFlags, Children}}.

child(Mod, worker) ->
    #{id       => Mod,
      start    => {Mod, start_link, []},
      restart  => permanent,
      shutdown => 5000,
      type     => worker,
      modules  => [Mod]};
child(Mod, supervisor) ->
    #{id       => Mod,
      start    => {Mod, start_link, []},
      restart  => permanent,
      shutdown => infinity,
      type     => supervisor,
      modules  => [Mod]}.
