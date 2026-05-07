%%% =====================================================================
%%% tropos.hrl  --  shared records, type specs, protocol constants.
%%% =====================================================================

-ifndef(TROPOS_HRL).
-define(TROPOS_HRL, true).

%% --- M3UA message classes (RFC 4666 §3.1.2) -------------------------
-define(M3UA_VERSION,        16#01).
-define(MSG_CLASS_MGMT,      16#00).
-define(MSG_CLASS_TRANSFER,  16#01).
-define(MSG_CLASS_SSNM,      16#02).
-define(MSG_CLASS_ASPSM,     16#03).
-define(MSG_CLASS_ASPTM,     16#04).
-define(MSG_CLASS_RKM,       16#09).

%% ASPSM message types
-define(ASPSM_ASPUP,         16#01).
-define(ASPSM_ASPDN,         16#02).
-define(ASPSM_BEAT,          16#03).
-define(ASPSM_ASPUP_ACK,     16#04).
-define(ASPSM_ASPDN_ACK,     16#05).
-define(ASPSM_BEAT_ACK,      16#06).

%% ASPTM message types
-define(ASPTM_ASPAC,         16#01).
-define(ASPTM_ASPIA,         16#02).
-define(ASPTM_ASPAC_ACK,     16#03).
-define(ASPTM_ASPIA_ACK,     16#04).

%% Common parameter tags
-define(PARAM_NETWORK_APPEARANCE, 16#0200).
-define(PARAM_ROUTING_CONTEXT,    16#0006).
-define(PARAM_PROTOCOL_DATA,      16#0210).
-define(PARAM_CORRELATION_ID,     16#0013).
-define(PARAM_AFFECTED_PC,        16#0212).
-define(PARAM_TRAFFIC_MODE,       16#000B).

%% Service Indicator (SI) values for SS7 user parts
-define(SI_SCCP,             3).
-define(SI_TUP,              4).
-define(SI_ISUP,             5).

%% --- Records --------------------------------------------------------

-record(point_code, {
    family :: itu | ansi,           % ITU = 14 bit, ANSI = 24 bit
    value  :: non_neg_integer()     % packed integer form
}).

%% MTP3 routing label (per Q.704)
-record(label, {
    dpc  :: #point_code{},
    opc  :: #point_code{},
    sls  :: 0..15                   % signalling link selection
}).

%% MSU (Message Signal Unit) at MTP3
-record(msu, {
    label     :: #label{},
    si        :: 0..15,             % service indicator
    ni        :: 0..3,              % network indicator
    payload   :: binary()           % SCCP/ISUP/etc.
}).

%% SCCP UDT/XUDT message
-record(sccp_msg, {
    type        :: udt | xudt | ludt,
    proto_class :: 0 | 1,
    handling    :: discard | return,
    called      :: map(),           % #{ssn, gt, pc}
    calling     :: map(),
    data        :: binary(),
    hop_counter :: non_neg_integer()
}).

%% TCAP transaction state
-record(tcap_tx, {
    otid     :: binary(),
    dtid     :: binary() | undefined,
    state    :: idle | init_sent | init_recv | active | ending,
    peer     :: #point_code{},
    started  :: integer(),          % erlang:monotonic_time(millisecond)
    timer    :: reference() | undefined,
    invokes  :: map()               % invoke-id -> opcode
}).

%% Routing key for an Application Server
-record(rk, {
    dpc :: #point_code{} | any,
    opc :: #point_code{} | any,
    si  :: 0..15 | any
}).

%% Application Server
-record(as, {
    name    :: string(),
    rk      :: #rk{},
    mode    :: loadshare | broadcast | override,
    asps    :: [string()],          % member ASP identifiers
    active  :: [string()]            % currently ACTIVE members
}).

%% ASP context
-record(asp, {
    name        :: string(),
    pid         :: pid() | undefined,
    assoc_id    :: integer() | undefined,
    state       :: down | inactive | active,
    last_beat   :: integer()
}).

-define(SCTP_PPID_M3UA, 3).

-endif.
