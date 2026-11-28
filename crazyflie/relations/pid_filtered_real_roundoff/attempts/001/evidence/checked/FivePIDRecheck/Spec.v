From Stdlib Require Import List String ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDSupport Require Import Contract.
From FivePIDRecheckSupport Require Import MathGuards.
Import ListNotations.
Local Open Scope string_scope.
Local Open Scope Z_scope.
Fixpoint source_tail(n:nat)(st:statement):statement:=match n,st with O,_=>st|S k,Ssequence _ rest=>source_tail k rest|_,_=>Sskip end.
Definition head(n:nat):statement:=match source_tail n(fn_body Source.f_pidUpdate)with Ssequence a _=>a|a=>a end.
Definition yes(st:statement):statement:=match st with Sifthenelse _ a _=>a|_=>Sskip end.
Definition no(st:statement):statement:=match st with Sifthenelse _ _ a=>a|_=>Sskip end.
Definition allowed_statements:list statement:=
 map(fun n=>source_tail n(fn_body Source.f_pidUpdate))(seq 0 20)++map head(seq 0 20)++
 [Sskip;no(head 7);yes(head 12);yes(head 17)].
Definition helper_functions:list function:=[Source.f___FLOAT_BITS;Source.f_fminf;Source.f_fmaxf;Source.f_constrain].
Definition SourceControl(st:Csem.state):Prop:=match st with
 |State f code _ _ _=>(f=Source.f_pidUpdate /\In code allowed_statements)\/In f helper_functions
 |ExprState f a _ e m=>In f(Source.f_pidUpdate::helper_functions) /\
   (f=Source.f_pidUpdate->fp_math_guarded Execution.ge e m a)
 |Callstate(Internal f)_ _ _=>In f(Source.f_pidUpdate::helper_functions)
 |Callstate(External _ _ _ _)_ _ _=>False
 |Returnstate _ _ _=>True|Stuckstate=>False end.
Definition RuntimeSourceControl:Prop:=forall args m,Precondition args m->forall t st,
 star Csem.step Execution.ge(Execution.entry args m)t st->SourceControl st.
Definition PointerSafety:Prop:=forall args m,Precondition args m->no_error Execution.ge(Execution.entry args m).
Definition Wrapper112(m:mem)(b:block):Prop:=Mem.range_perm m b 0 112 Cur Writable.
Definition LoopSafety:Prop:=forall m b before,Wrapper112 m b->Wrapper112 m before->forall j,
 0<=j<112->0<=j<18446744073709551616 /\Int64.unsigned(Int64.repr j)=j /\
 Mem.valid_block m b /\Mem.valid_block m before /\
 Mem.valid_access m Mint8unsigned b j Readable /\Mem.valid_access m Mint8unsigned before j Writable.
Definition Field(m:mem)(b:block)(p:ptrofs)(j:nat)(P:float32->Prop):Prop:=exists z,Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle z)/\P z.
Definition Assertion(k:nat):Prop:=forall b p s y m,PidMemory m b p s->Domain s y->forall v mf,
 Returns[Vptr b p;Vsingle y;Vint Int.zero]m v mf->
 match k with
 |1%nat=>exists z,v=Vsingle z /\finite32 z
 |2%nat=>Field mf b p 1%nat finite32/\Field mf b p 4%nat finite32/\Field mf b p 3%nat finite32
 |3%nat=>Field mf b p 9%nat finite32/\Field mf b p 11%nat finite32/\Field mf b p 10%nat finite32/\Field mf b p 12%nat finite32
 |4%nat=>Field mf b p 1%nat(fun z=>Bounded z 32)
 |5%nat=>Field mf b p 4%nat(fun z=>Bounded z 4096)
 |6%nat=>Field mf b p 3%nat(fun z=>Bounded z 64)
 |7%nat=>exists z,v=Vsingle z /\Bounded z 256
 |8%nat=>Field mf b p 2%nat(fun z=>Float32.to_bits z=Float32.to_bits y)
 |9%nat=>Frame m mf b p dirty
 |_=>False end.
Inductive Kind:=Kpointer|Ksource|Kloop|Kassert(n:nat).
Definition property_table:list(string*Kind):=[
 ("lpf2pApply.pointer_dereference.1",Ksource);
 ("lpf2pApply.pointer_dereference.2",Ksource);
 ("lpf2pApply.pointer_dereference.3",Ksource);
 ("lpf2pApply.pointer_dereference.4",Ksource);
 ("lpf2pApply.pointer_dereference.5",Ksource);
 ("lpf2pApply.pointer_dereference.6",Ksource);
 ("lpf2pApply.pointer_dereference.7",Ksource);
 ("lpf2pApply.pointer_dereference.8",Ksource);
 ("lpf2pApply.pointer_dereference.9",Ksource);
 ("lpf2pApply.pointer_dereference.10",Ksource);
 ("lpf2pApply.pointer_dereference.11",Ksource);
 ("lpf2pApply.pointer_dereference.12",Ksource);
 ("lpf2pApply.NaN.1",Ksource);
 ("lpf2pApply.overflow.1",Ksource);
 ("lpf2pApply.NaN.2",Ksource);
 ("lpf2pApply.overflow.2",Ksource);
 ("lpf2pApply.pointer_dereference.13",Ksource);
 ("lpf2pApply.pointer_dereference.14",Ksource);
 ("lpf2pApply.pointer_dereference.15",Ksource);
 ("lpf2pApply.pointer_dereference.16",Ksource);
 ("lpf2pApply.pointer_dereference.17",Ksource);
 ("lpf2pApply.pointer_dereference.18",Ksource);
 ("lpf2pApply.pointer_dereference.19",Ksource);
 ("lpf2pApply.pointer_dereference.20",Ksource);
 ("lpf2pApply.pointer_dereference.21",Ksource);
 ("lpf2pApply.pointer_dereference.22",Ksource);
 ("lpf2pApply.pointer_dereference.23",Ksource);
 ("lpf2pApply.pointer_dereference.24",Ksource);
 ("lpf2pApply.NaN.3",Ksource);
 ("lpf2pApply.overflow.3",Ksource);
 ("lpf2pApply.NaN.4",Ksource);
 ("lpf2pApply.overflow.4",Ksource);
 ("lpf2pApply.pointer_dereference.25",Ksource);
 ("lpf2pApply.pointer_dereference.26",Ksource);
 ("lpf2pApply.pointer_dereference.27",Ksource);
 ("lpf2pApply.pointer_dereference.28",Ksource);
 ("lpf2pApply.pointer_dereference.29",Ksource);
 ("lpf2pApply.pointer_dereference.30",Ksource);
 ("lpf2pApply.NaN.5",Ksource);
 ("lpf2pApply.overflow.5",Ksource);
 ("lpf2pApply.pointer_dereference.31",Ksource);
 ("lpf2pApply.pointer_dereference.32",Ksource);
 ("lpf2pApply.pointer_dereference.33",Ksource);
 ("lpf2pApply.pointer_dereference.34",Ksource);
 ("lpf2pApply.pointer_dereference.35",Ksource);
 ("lpf2pApply.pointer_dereference.36",Ksource);
 ("lpf2pApply.pointer_dereference.37",Ksource);
 ("lpf2pApply.pointer_dereference.38",Ksource);
 ("lpf2pApply.pointer_dereference.39",Ksource);
 ("lpf2pApply.pointer_dereference.40",Ksource);
 ("lpf2pApply.pointer_dereference.41",Ksource);
 ("lpf2pApply.pointer_dereference.42",Ksource);
 ("lpf2pApply.NaN.6",Ksource);
 ("lpf2pApply.overflow.6",Ksource);
 ("lpf2pApply.NaN.7",Ksource);
 ("lpf2pApply.overflow.7",Ksource);
 ("lpf2pApply.pointer_dereference.43",Ksource);
 ("lpf2pApply.pointer_dereference.44",Ksource);
 ("lpf2pApply.pointer_dereference.45",Ksource);
 ("lpf2pApply.pointer_dereference.46",Ksource);
 ("lpf2pApply.pointer_dereference.47",Ksource);
 ("lpf2pApply.pointer_dereference.48",Ksource);
 ("lpf2pApply.pointer_dereference.49",Ksource);
 ("lpf2pApply.pointer_dereference.50",Ksource);
 ("lpf2pApply.pointer_dereference.51",Ksource);
 ("lpf2pApply.pointer_dereference.52",Ksource);
 ("lpf2pApply.pointer_dereference.53",Ksource);
 ("lpf2pApply.pointer_dereference.54",Ksource);
 ("lpf2pApply.NaN.8",Ksource);
 ("lpf2pApply.overflow.8",Ksource);
 ("lpf2pApply.NaN.9",Ksource);
 ("lpf2pApply.overflow.9",Ksource);
 ("lpf2pApply.pointer_dereference.55",Ksource);
 ("lpf2pApply.pointer_dereference.56",Ksource);
 ("lpf2pApply.pointer_dereference.57",Ksource);
 ("lpf2pApply.pointer_dereference.58",Ksource);
 ("lpf2pApply.pointer_dereference.59",Ksource);
 ("lpf2pApply.pointer_dereference.60",Ksource);
 ("main.array_bounds.1",Kloop);
 ("main.pointer_arithmetic.1",Kloop);
 ("main.pointer_arithmetic.2",Kloop);
 ("main.pointer_dereference.1",Kloop);
 ("main.pointer_dereference.2",Kloop);
 ("main.assertion.1",(Kassert 1%nat));
 ("main.assertion.2",(Kassert 2%nat));
 ("main.assertion.3",(Kassert 3%nat));
 ("main.assertion.4",(Kassert 4%nat));
 ("main.assertion.5",(Kassert 5%nat));
 ("main.assertion.6",(Kassert 6%nat));
 ("main.assertion.7",(Kassert 7%nat));
 ("main.assertion.8",(Kassert 8%nat));
 ("main.pointer_arithmetic.3",Kloop);
 ("main.pointer_arithmetic.4",Kloop);
 ("main.pointer_dereference.3",Kloop);
 ("main.pointer_dereference.4",Kloop);
 ("main.array_bounds.2",Kloop);
 ("main.assertion.9",(Kassert 9%nat));
 ("pidUpdate.pointer_dereference.1",Kpointer);
 ("pidUpdate.pointer_dereference.2",Kpointer);
 ("pidUpdate.pointer_dereference.3",Kpointer);
 ("pidUpdate.pointer_dereference.4",Kpointer);
 ("pidUpdate.pointer_dereference.5",Kpointer);
 ("pidUpdate.pointer_dereference.6",Kpointer);
 ("pidUpdate.pointer_dereference.7",Kpointer);
 ("pidUpdate.pointer_dereference.8",Kpointer);
 ("pidUpdate.pointer_dereference.9",Kpointer);
 ("pidUpdate.pointer_dereference.10",Kpointer);
 ("pidUpdate.pointer_dereference.11",Kpointer);
 ("pidUpdate.pointer_dereference.12",Kpointer);
 ("pidUpdate.NaN.1",Ksource);
 ("pidUpdate.overflow.1",Ksource);
 ("pidUpdate.pointer_dereference.13",Ksource);
 ("pidUpdate.pointer_dereference.14",Ksource);
 ("pidUpdate.pointer_dereference.15",Ksource);
 ("pidUpdate.pointer_dereference.16",Ksource);
 ("pidUpdate.pointer_dereference.17",Ksource);
 ("pidUpdate.pointer_dereference.18",Ksource);
 ("pidUpdate.overflow.2",Ksource);
 ("pidUpdate.pointer_dereference.19",Ksource);
 ("pidUpdate.pointer_dereference.20",Ksource);
 ("pidUpdate.pointer_dereference.21",Ksource);
 ("pidUpdate.pointer_dereference.22",Ksource);
 ("pidUpdate.pointer_dereference.23",Ksource);
 ("pidUpdate.pointer_dereference.24",Ksource);
 ("pidUpdate.overflow.3",Ksource);
 ("pidUpdate.pointer_dereference.25",Kpointer);
 ("pidUpdate.pointer_dereference.26",Kpointer);
 ("pidUpdate.pointer_dereference.27",Kpointer);
 ("pidUpdate.pointer_dereference.28",Kpointer);
 ("pidUpdate.pointer_dereference.29",Kpointer);
 ("pidUpdate.pointer_dereference.30",Kpointer);
 ("pidUpdate.pointer_dereference.31",Kpointer);
 ("pidUpdate.pointer_dereference.32",Kpointer);
 ("pidUpdate.pointer_dereference.33",Kpointer);
 ("pidUpdate.pointer_dereference.34",Kpointer);
 ("pidUpdate.pointer_dereference.35",Kpointer);
 ("pidUpdate.pointer_dereference.36",Kpointer);
 ("pidUpdate.pointer_dereference.37",Kpointer);
 ("pidUpdate.pointer_dereference.38",Kpointer);
 ("pidUpdate.pointer_dereference.39",Kpointer);
 ("pidUpdate.pointer_dereference.40",Kpointer);
 ("pidUpdate.pointer_dereference.41",Kpointer);
 ("pidUpdate.pointer_dereference.42",Kpointer);
 ("pidUpdate.NaN.2",Ksource);
 ("pidUpdate.overflow.4",Ksource);
 ("pidUpdate.pointer_dereference.43",Kpointer);
 ("pidUpdate.pointer_dereference.44",Kpointer);
 ("pidUpdate.pointer_dereference.45",Kpointer);
 ("pidUpdate.pointer_dereference.46",Kpointer);
 ("pidUpdate.pointer_dereference.47",Kpointer);
 ("pidUpdate.pointer_dereference.48",Kpointer);
 ("pidUpdate.NaN.3",Ksource);
 ("pidUpdate.overflow.5",Ksource);
 ("pidUpdate.pointer_dereference.49",Kpointer);
 ("pidUpdate.pointer_dereference.50",Kpointer);
 ("pidUpdate.pointer_dereference.51",Kpointer);
 ("pidUpdate.pointer_dereference.52",Kpointer);
 ("pidUpdate.pointer_dereference.53",Kpointer);
 ("pidUpdate.pointer_dereference.54",Kpointer);
 ("pidUpdate.NaN.4",Ksource);
 ("pidUpdate.overflow.6",Ksource);
 ("pidUpdate.overflow.7",Ksource);
 ("pidUpdate.overflow.8",Ksource);
 ("pidUpdate.pointer_dereference.55",Kpointer);
 ("pidUpdate.pointer_dereference.56",Kpointer);
 ("pidUpdate.pointer_dereference.57",Kpointer);
 ("pidUpdate.pointer_dereference.58",Kpointer);
 ("pidUpdate.pointer_dereference.59",Kpointer);
 ("pidUpdate.pointer_dereference.60",Kpointer);
 ("pidUpdate.pointer_dereference.61",Ksource);
 ("pidUpdate.pointer_dereference.62",Ksource);
 ("pidUpdate.pointer_dereference.63",Ksource);
 ("pidUpdate.pointer_dereference.64",Ksource);
 ("pidUpdate.pointer_dereference.65",Ksource);
 ("pidUpdate.pointer_dereference.66",Ksource);
 ("pidUpdate.NaN.5",Ksource);
 ("pidUpdate.overflow.9",Ksource);
 ("pidUpdate.pointer_dereference.67",Ksource);
 ("pidUpdate.pointer_dereference.68",Ksource);
 ("pidUpdate.pointer_dereference.69",Ksource);
 ("pidUpdate.pointer_dereference.70",Ksource);
 ("pidUpdate.pointer_dereference.71",Ksource);
 ("pidUpdate.pointer_dereference.72",Ksource);
 ("pidUpdate.pointer_dereference.73",Kpointer);
 ("pidUpdate.pointer_dereference.74",Kpointer);
 ("pidUpdate.pointer_dereference.75",Kpointer);
 ("pidUpdate.pointer_dereference.76",Kpointer);
 ("pidUpdate.pointer_dereference.77",Kpointer);
 ("pidUpdate.pointer_dereference.78",Kpointer);
 ("pidUpdate.pointer_dereference.79",Kpointer);
 ("pidUpdate.pointer_dereference.80",Kpointer);
 ("pidUpdate.pointer_dereference.81",Kpointer);
 ("pidUpdate.pointer_dereference.82",Kpointer);
 ("pidUpdate.pointer_dereference.83",Kpointer);
 ("pidUpdate.pointer_dereference.84",Kpointer);
 ("pidUpdate.NaN.6",Ksource);
 ("pidUpdate.overflow.10",Ksource);
 ("pidUpdate.pointer_dereference.85",Kpointer);
 ("pidUpdate.pointer_dereference.86",Kpointer);
 ("pidUpdate.pointer_dereference.87",Kpointer);
 ("pidUpdate.pointer_dereference.88",Kpointer);
 ("pidUpdate.pointer_dereference.89",Kpointer);
 ("pidUpdate.pointer_dereference.90",Kpointer);
 ("pidUpdate.pointer_dereference.91",Ksource);
 ("pidUpdate.pointer_dereference.92",Ksource);
 ("pidUpdate.pointer_dereference.93",Ksource);
 ("pidUpdate.pointer_dereference.94",Ksource);
 ("pidUpdate.pointer_dereference.95",Ksource);
 ("pidUpdate.pointer_dereference.96",Ksource);
 ("pidUpdate.pointer_dereference.97",Kpointer);
 ("pidUpdate.pointer_dereference.98",Kpointer);
 ("pidUpdate.pointer_dereference.99",Kpointer);
 ("pidUpdate.pointer_dereference.100",Kpointer);
 ("pidUpdate.pointer_dereference.101",Kpointer);
 ("pidUpdate.pointer_dereference.102",Kpointer);
 ("pidUpdate.pointer_dereference.103",Kpointer);
 ("pidUpdate.pointer_dereference.104",Kpointer);
 ("pidUpdate.pointer_dereference.105",Kpointer);
 ("pidUpdate.pointer_dereference.106",Kpointer);
 ("pidUpdate.pointer_dereference.107",Kpointer);
 ("pidUpdate.pointer_dereference.108",Kpointer);
 ("pidUpdate.pointer_dereference.109",Kpointer);
 ("pidUpdate.pointer_dereference.110",Kpointer);
 ("pidUpdate.pointer_dereference.111",Kpointer);
 ("pidUpdate.pointer_dereference.112",Kpointer);
 ("pidUpdate.pointer_dereference.113",Kpointer);
 ("pidUpdate.pointer_dereference.114",Kpointer);
 ("pidUpdate.NaN.7",Ksource);
 ("pidUpdate.overflow.11",Ksource);
 ("pidUpdate.pointer_dereference.115",Kpointer);
 ("pidUpdate.pointer_dereference.116",Kpointer);
 ("pidUpdate.pointer_dereference.117",Kpointer);
 ("pidUpdate.pointer_dereference.118",Kpointer);
 ("pidUpdate.pointer_dereference.119",Kpointer);
 ("pidUpdate.pointer_dereference.120",Kpointer);
 ("pidUpdate.NaN.8",Ksource);
 ("pidUpdate.overflow.12",Ksource);
 ("pidUpdate.pointer_dereference.121",Kpointer);
 ("pidUpdate.pointer_dereference.122",Kpointer);
 ("pidUpdate.pointer_dereference.123",Kpointer);
 ("pidUpdate.pointer_dereference.124",Kpointer);
 ("pidUpdate.pointer_dereference.125",Kpointer);
 ("pidUpdate.pointer_dereference.126",Kpointer);
 ("pidUpdate.pointer_dereference.127",Kpointer);
 ("pidUpdate.pointer_dereference.128",Kpointer);
 ("pidUpdate.pointer_dereference.129",Kpointer);
 ("pidUpdate.pointer_dereference.130",Kpointer);
 ("pidUpdate.pointer_dereference.131",Kpointer);
 ("pidUpdate.pointer_dereference.132",Kpointer);
 ("pidUpdate.pointer_dereference.133",Kpointer);
 ("pidUpdate.pointer_dereference.134",Kpointer);
 ("pidUpdate.pointer_dereference.135",Kpointer);
 ("pidUpdate.pointer_dereference.136",Kpointer);
 ("pidUpdate.pointer_dereference.137",Kpointer);
 ("pidUpdate.pointer_dereference.138",Kpointer);
 ("pidUpdate.NaN.9",Ksource);
 ("pidUpdate.overflow.13",Ksource);
 ("pidUpdate.NaN.10",Ksource);
 ("pidUpdate.overflow.14",Ksource);
 ("pidUpdate.pointer_dereference.139",Kpointer);
 ("pidUpdate.pointer_dereference.140",Kpointer);
 ("pidUpdate.pointer_dereference.141",Kpointer);
 ("pidUpdate.pointer_dereference.142",Kpointer);
 ("pidUpdate.pointer_dereference.143",Kpointer);
 ("pidUpdate.pointer_dereference.144",Kpointer);
 ("pidUpdate.pointer_dereference.145",Kpointer);
 ("pidUpdate.pointer_dereference.146",Kpointer);
 ("pidUpdate.pointer_dereference.147",Kpointer);
 ("pidUpdate.pointer_dereference.148",Kpointer);
 ("pidUpdate.pointer_dereference.149",Kpointer);
 ("pidUpdate.pointer_dereference.150",Kpointer);
 ("pidUpdate.pointer_dereference.151",Kpointer);
 ("pidUpdate.pointer_dereference.152",Kpointer);
 ("pidUpdate.pointer_dereference.153",Kpointer);
 ("pidUpdate.pointer_dereference.154",Kpointer);
 ("pidUpdate.pointer_dereference.155",Kpointer);
 ("pidUpdate.pointer_dereference.156",Kpointer);
 ("pidUpdate.pointer_dereference.157",Kpointer);
 ("pidUpdate.pointer_dereference.158",Kpointer);
 ("pidUpdate.pointer_dereference.159",Kpointer);
 ("pidUpdate.pointer_dereference.160",Kpointer);
 ("pidUpdate.pointer_dereference.161",Kpointer);
 ("pidUpdate.pointer_dereference.162",Kpointer);
 ("pidUpdate.pointer_dereference.163",Kpointer);
 ("pidUpdate.pointer_dereference.164",Kpointer);
 ("pidUpdate.pointer_dereference.165",Kpointer);
 ("pidUpdate.pointer_dereference.166",Kpointer);
 ("pidUpdate.pointer_dereference.167",Kpointer);
 ("pidUpdate.pointer_dereference.168",Kpointer);
 ("pidUpdate.pointer_dereference.169",Kpointer);
 ("pidUpdate.pointer_dereference.170",Kpointer);
 ("pidUpdate.pointer_dereference.171",Kpointer);
 ("pidUpdate.pointer_dereference.172",Kpointer);
 ("pidUpdate.pointer_dereference.173",Kpointer);
 ("pidUpdate.pointer_dereference.174",Kpointer);
 ("pidUpdate.NaN.11",Ksource);
 ("pidUpdate.overflow.15",Ksource);
 ("pidUpdate.pointer_dereference.175",Kpointer);
 ("pidUpdate.pointer_dereference.176",Kpointer);
 ("pidUpdate.pointer_dereference.177",Kpointer);
 ("pidUpdate.pointer_dereference.178",Kpointer);
 ("pidUpdate.pointer_dereference.179",Kpointer);
 ("pidUpdate.pointer_dereference.180",Kpointer);
 ("pidUpdate.NaN.12",Ksource);
 ("pidUpdate.overflow.16",Ksource);
 ("pidUpdate.pointer_dereference.181",Kpointer);
 ("pidUpdate.pointer_dereference.182",Kpointer);
 ("pidUpdate.pointer_dereference.183",Kpointer);
 ("pidUpdate.pointer_dereference.184",Kpointer);
 ("pidUpdate.pointer_dereference.185",Kpointer);
 ("pidUpdate.pointer_dereference.186",Kpointer);
 ("pidUpdate.pointer_dereference.187",Kpointer);
 ("pidUpdate.pointer_dereference.188",Kpointer);
 ("pidUpdate.pointer_dereference.189",Kpointer);
 ("pidUpdate.pointer_dereference.190",Kpointer);
 ("pidUpdate.pointer_dereference.191",Kpointer);
 ("pidUpdate.pointer_dereference.192",Kpointer);
 ("pidUpdate.pointer_dereference.193",Kpointer);
 ("pidUpdate.pointer_dereference.194",Kpointer);
 ("pidUpdate.pointer_dereference.195",Kpointer);
 ("pidUpdate.pointer_dereference.196",Kpointer);
 ("pidUpdate.pointer_dereference.197",Kpointer);
 ("pidUpdate.pointer_dereference.198",Kpointer);
 ("pidUpdate.NaN.13",Ksource);
 ("pidUpdate.overflow.17",Ksource);
 ("pidUpdate.pointer_dereference.199",Kpointer);
 ("pidUpdate.pointer_dereference.200",Kpointer);
 ("pidUpdate.pointer_dereference.201",Kpointer);
 ("pidUpdate.pointer_dereference.202",Kpointer);
 ("pidUpdate.pointer_dereference.203",Kpointer);
 ("pidUpdate.pointer_dereference.204",Kpointer);
 ("pidUpdate.NaN.14",Ksource);
 ("pidUpdate.overflow.18",Ksource);
 ("pidUpdate.pointer_dereference.205",Kpointer);
 ("pidUpdate.pointer_dereference.206",Kpointer);
 ("pidUpdate.pointer_dereference.207",Kpointer);
 ("pidUpdate.pointer_dereference.208",Kpointer);
 ("pidUpdate.pointer_dereference.209",Kpointer);
 ("pidUpdate.pointer_dereference.210",Kpointer);
 ("pidUpdate.pointer_dereference.211",Kpointer);
 ("pidUpdate.pointer_dereference.212",Kpointer);
 ("pidUpdate.pointer_dereference.213",Kpointer);
 ("pidUpdate.pointer_dereference.214",Kpointer);
 ("pidUpdate.pointer_dereference.215",Kpointer);
 ("pidUpdate.pointer_dereference.216",Kpointer)
].
Fixpoint lookup_property(id:string)(table:list(string*Kind)):option Kind:=match table with []=>None|(name,k)::rest=>if String.eqb id name then Some k else lookup_property id rest end.
Definition property_goal(id:string):Prop:=match lookup_property id property_table with
 Some Kpointer=>PointerSafety|Some Ksource=>RuntimeSourceControl|Some Kloop=>LoopSafety|Some(Kassert n)=>Assertion n|None=>False end.
