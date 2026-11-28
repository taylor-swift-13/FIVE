From Coq Require Import String List ZArith.
From compcert Require Import Coqlib Integers Floats Values AST Ctypes Cop Csyntax Csyntaxdefs.
Import Csyntaxdefs.CsyntaxNotations.
Local Open Scope Z_scope.
Local Open Scope string_scope.
Local Open Scope csyntax_scope.

Module Info.
  Definition version := "3.17".
  Definition build_number := "".
  Definition build_tag := "".
  Definition build_branch := "".
  Definition arch := "x86".
  Definition model := "64".
  Definition abi := "standard".
  Definition bitsize := 64.
  Definition big_endian := false.
  Definition source_file := "/home/yangfp/five/crazyflie/models/filterReset_cmath/align/model/preprocessed.i".
End Info.

Definition __93 : ident := $"_93".
Definition __95 : ident := $"_95".
Definition ___builtin_ais_annot : ident := $"__builtin_ais_annot".
Definition ___builtin_annot : ident := $"__builtin_annot".
Definition ___builtin_annot_intval : ident := $"__builtin_annot_intval".
Definition ___builtin_bswap : ident := $"__builtin_bswap".
Definition ___builtin_bswap16 : ident := $"__builtin_bswap16".
Definition ___builtin_bswap32 : ident := $"__builtin_bswap32".
Definition ___builtin_bswap64 : ident := $"__builtin_bswap64".
Definition ___builtin_clz : ident := $"__builtin_clz".
Definition ___builtin_clzl : ident := $"__builtin_clzl".
Definition ___builtin_clzll : ident := $"__builtin_clzll".
Definition ___builtin_ctz : ident := $"__builtin_ctz".
Definition ___builtin_ctzl : ident := $"__builtin_ctzl".
Definition ___builtin_ctzll : ident := $"__builtin_ctzll".
Definition ___builtin_debug : ident := $"__builtin_debug".
Definition ___builtin_expect : ident := $"__builtin_expect".
Definition ___builtin_fabs : ident := $"__builtin_fabs".
Definition ___builtin_fabsf : ident := $"__builtin_fabsf".
Definition ___builtin_fmadd : ident := $"__builtin_fmadd".
Definition ___builtin_fmax : ident := $"__builtin_fmax".
Definition ___builtin_fmin : ident := $"__builtin_fmin".
Definition ___builtin_fmsub : ident := $"__builtin_fmsub".
Definition ___builtin_fnmadd : ident := $"__builtin_fnmadd".
Definition ___builtin_fnmsub : ident := $"__builtin_fnmsub".
Definition ___builtin_fsqrt : ident := $"__builtin_fsqrt".
Definition ___builtin_membar : ident := $"__builtin_membar".
Definition ___builtin_memcpy_aligned : ident := $"__builtin_memcpy_aligned".
Definition ___builtin_read16_reversed : ident := $"__builtin_read16_reversed".
Definition ___builtin_read32_reversed : ident := $"__builtin_read32_reversed".
Definition ___builtin_sel : ident := $"__builtin_sel".
Definition ___builtin_sqrt : ident := $"__builtin_sqrt".
Definition ___builtin_unreachable : ident := $"__builtin_unreachable".
Definition ___builtin_va_arg : ident := $"__builtin_va_arg".
Definition ___builtin_va_copy : ident := $"__builtin_va_copy".
Definition ___builtin_va_end : ident := $"__builtin_va_end".
Definition ___builtin_va_start : ident := $"__builtin_va_start".
Definition ___builtin_write16_reversed : ident := $"__builtin_write16_reversed".
Definition ___builtin_write32_reversed : ident := $"__builtin_write32_reversed".
Definition ___compcert_i64_dtos : ident := $"__compcert_i64_dtos".
Definition ___compcert_i64_dtou : ident := $"__compcert_i64_dtou".
Definition ___compcert_i64_sar : ident := $"__compcert_i64_sar".
Definition ___compcert_i64_sdiv : ident := $"__compcert_i64_sdiv".
Definition ___compcert_i64_shl : ident := $"__compcert_i64_shl".
Definition ___compcert_i64_shr : ident := $"__compcert_i64_shr".
Definition ___compcert_i64_smod : ident := $"__compcert_i64_smod".
Definition ___compcert_i64_smulh : ident := $"__compcert_i64_smulh".
Definition ___compcert_i64_stod : ident := $"__compcert_i64_stod".
Definition ___compcert_i64_stof : ident := $"__compcert_i64_stof".
Definition ___compcert_i64_udiv : ident := $"__compcert_i64_udiv".
Definition ___compcert_i64_umod : ident := $"__compcert_i64_umod".
Definition ___compcert_i64_umulh : ident := $"__compcert_i64_umulh".
Definition ___compcert_i64_utod : ident := $"__compcert_i64_utod".
Definition ___compcert_i64_utof : ident := $"__compcert_i64_utof".
Definition ___compcert_va_composite : ident := $"__compcert_va_composite".
Definition ___compcert_va_float64 : ident := $"__compcert_va_float64".
Definition ___compcert_va_int32 : ident := $"__compcert_va_int32".
Definition ___compcert_va_int64 : ident := $"__compcert_va_int64".
Definition _a1 : ident := $"a1".
Definition _a2 : ident := $"a2".
Definition _b0 : ident := $"b0".
Definition _b1 : ident := $"b1".
Definition _b2 : ident := $"b2".
Definition _c : ident := $"c".
Definition _cutoffFreq : ident := $"cutoffFreq".
Definition _cutoff_freq : ident := $"cutoff_freq".
Definition _dFilter : ident := $"dFilter".
Definition _delay_element_1 : ident := $"delay_element_1".
Definition _delay_element_2 : ident := $"delay_element_2".
Definition _deriv : ident := $"deriv".
Definition _desired : ident := $"desired".
Definition _dt : ident := $"dt".
Definition _enableDFilter : ident := $"enableDFilter".
Definition _error : ident := $"error".
Definition _filterReset : ident := $"filterReset".
Definition _fr : ident := $"fr".
Definition _iLimit : ident := $"iLimit".
Definition _integ : ident := $"integ".
Definition _kd : ident := $"kd".
Definition _kff : ident := $"kff".
Definition _ki : ident := $"ki".
Definition _kp : ident := $"kp".
Definition _lpf2pInit : ident := $"lpf2pInit".
Definition _lpf2pSetCutoffFreq : ident := $"lpf2pSetCutoffFreq".
Definition _lpfData : ident := $"lpfData".
Definition _main : ident := $"main".
Definition _ohm : ident := $"ohm".
Definition _outD : ident := $"outD".
Definition _outFF : ident := $"outFF".
Definition _outI : ident := $"outI".
Definition _outP : ident := $"outP".
Definition _outputLimit : ident := $"outputLimit".
Definition _pid : ident := $"pid".
Definition _prevMeasured : ident := $"prevMeasured".
Definition _sample_freq : ident := $"sample_freq".
Definition _samplingRate : ident := $"samplingRate".

Definition f_lpf2pInit := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_lpfData, (tptr (Tstruct __93 noattr))) ::
                (_sample_freq, tfloat) :: (_cutoff_freq, tfloat) :: nil);
  fn_vars := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eseqor
                 (Ebinop Oeq
                   (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                     (tptr (Tstruct __93 noattr)))
                   (Ecast (Eval (Vint (Int.repr 0)) tint) (tptr tvoid)) tint)
                 (Ebinop Ole (Evalof (Evar _cutoff_freq tfloat) tfloat)
                   (Eval (Vsingle (Float32.of_bits (Int.repr 0))) tfloat)
                   tint) tint)
    (Sreturn None)
    Sskip)
  (Sdo (Ecall
         (Evalof
           (Evar _lpf2pSetCutoffFreq (Tfunction
                                       ((tptr (Tstruct __93 noattr)) ::
                                        tfloat :: tfloat :: nil) tvoid
                                       cc_default))
           (Tfunction
             ((tptr (Tstruct __93 noattr)) :: tfloat :: tfloat :: nil) tvoid
             cc_default))
         (Econs
           (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
             (tptr (Tstruct __93 noattr)))
           (Econs (Evalof (Evar _sample_freq tfloat) tfloat)
             (Econs (Evalof (Evar _cutoff_freq tfloat) tfloat) Enil))) tvoid)))
|}.

Definition f_lpf2pSetCutoffFreq := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_lpfData, (tptr (Tstruct __93 noattr))) ::
                (_sample_freq, tfloat) :: (_cutoff_freq, tfloat) :: nil);
  fn_vars := ((_fr, tfloat) :: (_ohm, tfloat) :: (_c, tfloat) :: nil);
  fn_body :=
(Ssequence
  (Sdo (Eassign (Evar _fr tfloat)
         (Ebinop Odiv (Evalof (Evar _sample_freq tfloat) tfloat)
           (Evalof (Evar _cutoff_freq tfloat) tfloat) tfloat) tfloat))
  (Ssequence
    (Sdo (Eassign (Evar _ohm tfloat)
           (Ebinop Oadd
             (Ebinop Odiv
               (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
               (Evalof (Evar _fr tfloat) tfloat) tfloat)
             (Ebinop Omul
               (Ebinop Omul
                 (Ebinop Odiv
                   (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                   (Evalof (Evar _fr tfloat) tfloat) tfloat)
                 (Ebinop Omul
                   (Ebinop Odiv
                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                     (Evalof (Evar _fr tfloat) tfloat) tfloat)
                   (Ebinop Odiv
                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                     (Evalof (Evar _fr tfloat) tfloat) tfloat) tfloat)
                 tfloat)
               (Ebinop Oadd
                 (Eval (Vsingle (Float32.of_bits (Int.repr 1051372203))) tfloat)
                 (Ebinop Omul
                   (Ebinop Omul
                     (Ebinop Odiv
                       (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                       (Evalof (Evar _fr tfloat) tfloat) tfloat)
                     (Ebinop Odiv
                       (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                       (Evalof (Evar _fr tfloat) tfloat) tfloat) tfloat)
                   (Ebinop Oadd
                     (Eval (Vsingle (Float32.of_bits (Int.repr 1040746633))) tfloat)
                     (Ebinop Omul
                       (Ebinop Omul
                         (Ebinop Odiv
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                           (Evalof (Evar _fr tfloat) tfloat) tfloat)
                         (Ebinop Odiv
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                           (Evalof (Evar _fr tfloat) tfloat) tfloat) tfloat)
                       (Ebinop Oadd
                         (Eval (Vsingle (Float32.of_bits (Int.repr 1029508561))) tfloat)
                         (Ebinop Omul
                           (Ebinop Omul
                             (Ebinop Odiv
                               (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                               (Evalof (Evar _fr tfloat) tfloat) tfloat)
                             (Ebinop Odiv
                               (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                               (Evalof (Evar _fr tfloat) tfloat) tfloat)
                             tfloat)
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1018374052))) tfloat)
                           tfloat) tfloat) tfloat) tfloat) tfloat) tfloat)
               tfloat) tfloat) tfloat))
    (Ssequence
      (Sdo (Eassign (Evar _c tfloat)
             (Ebinop Oadd
               (Ebinop Oadd
                 (Eval (Vsingle (Float32.of_bits (Int.repr 1065353216))) tfloat)
                 (Ebinop Omul
                   (Ebinop Omul
                     (Eval (Vsingle (Float32.of_bits (Int.repr 1073741824))) tfloat)
                     (Ebinop Oadd
                       (Eval (Vsingle (Float32.of_bits (Int.repr 1065353216))) tfloat)
                       (Ebinop Omul
                         (Ebinop Omul
                           (Ebinop Odiv
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                             tfloat)
                           (Ebinop Odiv
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                             tfloat) tfloat)
                         (Ebinop Oadd
                           (Eunop Oneg
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1056964608))) tfloat)
                             tfloat)
                           (Ebinop Omul
                             (Ebinop Omul
                               (Ebinop Odiv
                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                 tfloat)
                               (Ebinop Odiv
                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                 tfloat) tfloat)
                             (Ebinop Oadd
                               (Eval (Vsingle (Float32.of_bits (Int.repr 1026206379))) tfloat)
                               (Ebinop Omul
                                 (Ebinop Omul
                                   (Ebinop Odiv
                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                     tfloat)
                                   (Ebinop Odiv
                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                     tfloat) tfloat)
                                 (Ebinop Oadd
                                   (Eunop Oneg
                                     (Eval (Vsingle (Float32.of_bits (Int.repr 985008993))) tfloat)
                                     tfloat)
                                   (Ebinop Omul
                                     (Ebinop Omul
                                       (Ebinop Odiv
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                         tfloat)
                                       (Ebinop Odiv
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                         tfloat) tfloat)
                                     (Ebinop Oadd
                                       (Eval (Vsingle (Float32.of_bits (Int.repr 936381697))) tfloat)
                                       (Ebinop Omul
                                         (Ebinop Omul
                                           (Ebinop Odiv
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                             tfloat)
                                           (Ebinop Odiv
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                             tfloat) tfloat)
                                         (Eunop Oneg
                                           (Eval (Vsingle (Float32.of_bits (Int.repr 882111102))) tfloat)
                                           tfloat) tfloat) tfloat) tfloat)
                                   tfloat) tfloat) tfloat) tfloat) tfloat)
                         tfloat) tfloat) tfloat)
                   (Evalof (Evar _ohm tfloat) tfloat) tfloat) tfloat)
               (Ebinop Omul (Evalof (Evar _ohm tfloat) tfloat)
                 (Evalof (Evar _ohm tfloat) tfloat) tfloat) tfloat) tfloat))
      (Ssequence
        (Sdo (Eassign
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                       (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                   (Tstruct __93 noattr)) _b0 tfloat)
               (Ebinop Odiv
                 (Ebinop Omul (Evalof (Evar _ohm tfloat) tfloat)
                   (Evalof (Evar _ohm tfloat) tfloat) tfloat)
                 (Evalof (Evar _c tfloat) tfloat) tfloat) tfloat))
        (Ssequence
          (Sdo (Eassign
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                         (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                     (Tstruct __93 noattr)) _b1 tfloat)
                 (Ebinop Omul
                   (Eval (Vsingle (Float32.of_bits (Int.repr 1073741824))) tfloat)
                   (Evalof
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b0
                       tfloat) tfloat) tfloat) tfloat))
          (Ssequence
            (Sdo (Eassign
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                           (tptr (Tstruct __93 noattr)))
                         (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b2
                     tfloat)
                   (Evalof
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b0
                       tfloat) tfloat) tfloat))
            (Ssequence
              (Sdo (Eassign
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr)) _a1
                       tfloat)
                     (Ebinop Odiv
                       (Ebinop Omul
                         (Eval (Vsingle (Float32.of_bits (Int.repr 1073741824))) tfloat)
                         (Ebinop Osub
                           (Ebinop Omul (Evalof (Evar _ohm tfloat) tfloat)
                             (Evalof (Evar _ohm tfloat) tfloat) tfloat)
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1065353216))) tfloat)
                           tfloat) tfloat) (Evalof (Evar _c tfloat) tfloat)
                       tfloat) tfloat))
              (Ssequence
                (Sdo (Eassign
                       (Efield
                         (Evalof
                           (Ederef
                             (Evalof
                               (Evar _lpfData (tptr (Tstruct __93 noattr)))
                               (tptr (Tstruct __93 noattr)))
                             (Tstruct __93 noattr)) (Tstruct __93 noattr))
                         _a2 tfloat)
                       (Ebinop Odiv
                         (Ebinop Oadd
                           (Ebinop Osub
                             (Eval (Vsingle (Float32.of_bits (Int.repr 1065353216))) tfloat)
                             (Ebinop Omul
                               (Ebinop Omul
                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1073741824))) tfloat)
                                 (Ebinop Oadd
                                   (Eval (Vsingle (Float32.of_bits (Int.repr 1065353216))) tfloat)
                                   (Ebinop Omul
                                     (Ebinop Omul
                                       (Ebinop Odiv
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                         tfloat)
                                       (Ebinop Odiv
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                         tfloat) tfloat)
                                     (Ebinop Oadd
                                       (Eunop Oneg
                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1056964608))) tfloat)
                                         tfloat)
                                       (Ebinop Omul
                                         (Ebinop Omul
                                           (Ebinop Odiv
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                             tfloat)
                                           (Ebinop Odiv
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                             (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                             tfloat) tfloat)
                                         (Ebinop Oadd
                                           (Eval (Vsingle (Float32.of_bits (Int.repr 1026206379))) tfloat)
                                           (Ebinop Omul
                                             (Ebinop Omul
                                               (Ebinop Odiv
                                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                 tfloat)
                                               (Ebinop Odiv
                                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                 (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                 tfloat) tfloat)
                                             (Ebinop Oadd
                                               (Eunop Oneg
                                                 (Eval (Vsingle (Float32.of_bits (Int.repr 985008993))) tfloat)
                                                 tfloat)
                                               (Ebinop Omul
                                                 (Ebinop Omul
                                                   (Ebinop Odiv
                                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                     tfloat)
                                                   (Ebinop Odiv
                                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                     (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                     tfloat) tfloat)
                                                 (Ebinop Oadd
                                                   (Eval (Vsingle (Float32.of_bits (Int.repr 936381697))) tfloat)
                                                   (Ebinop Omul
                                                     (Ebinop Omul
                                                       (Ebinop Odiv
                                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                         tfloat)
                                                       (Ebinop Odiv
                                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1078530011))) tfloat)
                                                         (Eval (Vsingle (Float32.of_bits (Int.repr 1082130432))) tfloat)
                                                         tfloat) tfloat)
                                                     (Eunop Oneg
                                                       (Eval (Vsingle (Float32.of_bits (Int.repr 882111102))) tfloat)
                                                       tfloat) tfloat)
                                                   tfloat) tfloat) tfloat)
                                             tfloat) tfloat) tfloat) tfloat)
                                     tfloat) tfloat) tfloat)
                               (Evalof (Evar _ohm tfloat) tfloat) tfloat)
                             tfloat)
                           (Ebinop Omul (Evalof (Evar _ohm tfloat) tfloat)
                             (Evalof (Evar _ohm tfloat) tfloat) tfloat)
                           tfloat) (Evalof (Evar _c tfloat) tfloat) tfloat)
                       tfloat))
                (Ssequence
                  (Sdo (Eassign
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _lpfData (tptr (Tstruct __93 noattr)))
                                 (tptr (Tstruct __93 noattr)))
                               (Tstruct __93 noattr)) (Tstruct __93 noattr))
                           _delay_element_1 tfloat)
                         (Eval (Vsingle (Float32.of_bits (Int.repr 0))) tfloat)
                         tfloat))
                  (Sdo (Eassign
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _lpfData (tptr (Tstruct __93 noattr)))
                                 (tptr (Tstruct __93 noattr)))
                               (Tstruct __93 noattr)) (Tstruct __93 noattr))
                           _delay_element_2 tfloat)
                         (Eval (Vsingle (Float32.of_bits (Int.repr 0))) tfloat)
                         tfloat)))))))))))
|}.

Definition f_filterReset := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_pid, (tptr (Tstruct __95 noattr))) ::
                (_samplingRate, tfloat) :: (_cutoffFreq, tfloat) ::
                (_enableDFilter, tbool) :: nil);
  fn_vars := nil;
  fn_body :=
(Ssequence
  (Sdo (Eassign
         (Efield
           (Evalof
             (Ederef
               (Evalof (Evar _pid (tptr (Tstruct __95 noattr)))
                 (tptr (Tstruct __95 noattr))) (Tstruct __95 noattr))
             (Tstruct __95 noattr)) _enableDFilter tbool)
         (Evalof (Evar _enableDFilter tbool) tbool) tbool))
  (Sifthenelse (Evalof
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _pid (tptr (Tstruct __95 noattr)))
                         (tptr (Tstruct __95 noattr))) (Tstruct __95 noattr))
                     (Tstruct __95 noattr)) _enableDFilter tbool) tbool)
    (Sdo (Ecall
           (Evalof
             (Evar _lpf2pInit (Tfunction
                                ((tptr (Tstruct __93 noattr)) :: tfloat ::
                                 tfloat :: nil) tvoid cc_default))
             (Tfunction
               ((tptr (Tstruct __93 noattr)) :: tfloat :: tfloat :: nil)
               tvoid cc_default))
           (Econs
             (Eaddrof
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _pid (tptr (Tstruct __95 noattr)))
                       (tptr (Tstruct __95 noattr))) (Tstruct __95 noattr))
                   (Tstruct __95 noattr)) _dFilter (Tstruct __93 noattr))
               (tptr (Tstruct __93 noattr)))
             (Econs (Evalof (Evar _samplingRate tfloat) tfloat)
               (Econs (Evalof (Evar _cutoffFreq tfloat) tfloat) Enil)))
           tvoid))
    Sskip))
|}.

Definition composites : list composite_definition :=
(Composite __93 Struct
   (Member_plain _a1 tfloat :: Member_plain _a2 tfloat ::
    Member_plain _b0 tfloat :: Member_plain _b1 tfloat ::
    Member_plain _b2 tfloat :: Member_plain _delay_element_1 tfloat ::
    Member_plain _delay_element_2 tfloat :: nil)
   noattr ::
 Composite __95 Struct
   (Member_plain _desired tfloat :: Member_plain _error tfloat ::
    Member_plain _prevMeasured tfloat :: Member_plain _integ tfloat ::
    Member_plain _deriv tfloat :: Member_plain _kp tfloat ::
    Member_plain _ki tfloat :: Member_plain _kd tfloat ::
    Member_plain _kff tfloat :: Member_plain _outP tfloat ::
    Member_plain _outI tfloat :: Member_plain _outD tfloat ::
    Member_plain _outFF tfloat :: Member_plain _iLimit tfloat ::
    Member_plain _outputLimit tfloat :: Member_plain _dt tfloat ::
    Member_plain _dFilter (Tstruct __93 noattr) ::
    Member_plain _enableDFilter tbool :: nil)
   noattr :: nil).

Definition global_definitions : list (ident * globdef fundef type) :=
((___compcert_va_int32,
   Gfun(External (EF_runtime "__compcert_va_int32"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tvoid) :: nil) tuint cc_default)) ::
 (___compcert_va_int64,
   Gfun(External (EF_runtime "__compcert_va_int64"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tvoid) :: nil) tulong cc_default)) ::
 (___compcert_va_float64,
   Gfun(External (EF_runtime "__compcert_va_float64"
                   (mksignature (AST.Xptr :: nil) AST.Xfloat cc_default))
     ((tptr tvoid) :: nil) tdouble cc_default)) ::
 (___compcert_va_composite,
   Gfun(External (EF_runtime "__compcert_va_composite"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (___compcert_i64_dtos,
   Gfun(External (EF_runtime "__compcert_i64_dtos"
                   (mksignature (AST.Xfloat :: nil) AST.Xlong cc_default))
     (tdouble :: nil) tlong cc_default)) ::
 (___compcert_i64_dtou,
   Gfun(External (EF_runtime "__compcert_i64_dtou"
                   (mksignature (AST.Xfloat :: nil) AST.Xlong cc_default))
     (tdouble :: nil) tulong cc_default)) ::
 (___compcert_i64_stod,
   Gfun(External (EF_runtime "__compcert_i64_stod"
                   (mksignature (AST.Xlong :: nil) AST.Xfloat cc_default))
     (tlong :: nil) tdouble cc_default)) ::
 (___compcert_i64_utod,
   Gfun(External (EF_runtime "__compcert_i64_utod"
                   (mksignature (AST.Xlong :: nil) AST.Xfloat cc_default))
     (tulong :: nil) tdouble cc_default)) ::
 (___compcert_i64_stof,
   Gfun(External (EF_runtime "__compcert_i64_stof"
                   (mksignature (AST.Xlong :: nil) AST.Xsingle cc_default))
     (tlong :: nil) tfloat cc_default)) ::
 (___compcert_i64_utof,
   Gfun(External (EF_runtime "__compcert_i64_utof"
                   (mksignature (AST.Xlong :: nil) AST.Xsingle cc_default))
     (tulong :: nil) tfloat cc_default)) ::
 (___compcert_i64_sdiv,
   Gfun(External (EF_runtime "__compcert_i64_sdiv"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_udiv,
   Gfun(External (EF_runtime "__compcert_i64_udiv"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___compcert_i64_smod,
   Gfun(External (EF_runtime "__compcert_i64_smod"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_umod,
   Gfun(External (EF_runtime "__compcert_i64_umod"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___compcert_i64_shl,
   Gfun(External (EF_runtime "__compcert_i64_shl"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tlong :: tint :: nil) tlong cc_default)) ::
 (___compcert_i64_shr,
   Gfun(External (EF_runtime "__compcert_i64_shr"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tulong :: tint :: nil) tulong cc_default)) ::
 (___compcert_i64_sar,
   Gfun(External (EF_runtime "__compcert_i64_sar"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tlong :: tint :: nil) tlong cc_default)) ::
 (___compcert_i64_smulh,
   Gfun(External (EF_runtime "__compcert_i64_smulh"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_umulh,
   Gfun(External (EF_runtime "__compcert_i64_umulh"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___builtin_ais_annot,
   Gfun(External (EF_builtin "__builtin_ais_annot"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_bswap64,
   Gfun(External (EF_builtin "__builtin_bswap64"
                   (mksignature (AST.Xlong :: nil) AST.Xlong cc_default))
     (tulong :: nil) tulong cc_default)) ::
 (___builtin_bswap,
   Gfun(External (EF_builtin "__builtin_bswap"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tuint cc_default)) ::
 (___builtin_bswap32,
   Gfun(External (EF_builtin "__builtin_bswap32"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tuint cc_default)) ::
 (___builtin_bswap16,
   Gfun(External (EF_builtin "__builtin_bswap16"
                   (mksignature (AST.Xint16unsigned :: nil)
                     AST.Xint16unsigned cc_default)) (tushort :: nil) tushort
     cc_default)) ::
 (___builtin_clz,
   Gfun(External (EF_builtin "__builtin_clz"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tint cc_default)) ::
 (___builtin_clzl,
   Gfun(External (EF_builtin "__builtin_clzl"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_clzll,
   Gfun(External (EF_builtin "__builtin_clzll"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_ctz,
   Gfun(External (EF_builtin "__builtin_ctz"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tint cc_default)) ::
 (___builtin_ctzl,
   Gfun(External (EF_builtin "__builtin_ctzl"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_ctzll,
   Gfun(External (EF_builtin "__builtin_ctzll"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_fabs,
   Gfun(External (EF_builtin "__builtin_fabs"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fabsf,
   Gfun(External (EF_builtin "__builtin_fabsf"
                   (mksignature (AST.Xsingle :: nil) AST.Xsingle cc_default))
     (tfloat :: nil) tfloat cc_default)) ::
 (___builtin_fsqrt,
   Gfun(External (EF_builtin "__builtin_fsqrt"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_sqrt,
   Gfun(External (EF_builtin "__builtin_sqrt"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_memcpy_aligned,
   Gfun(External (EF_builtin "__builtin_memcpy_aligned"
                   (mksignature
                     (AST.Xptr :: AST.Xptr :: AST.Xlong :: AST.Xlong :: nil)
                     AST.Xvoid cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: tulong :: nil) tvoid
     cc_default)) ::
 (___builtin_sel,
   Gfun(External (EF_builtin "__builtin_sel"
                   (mksignature (AST.Xbool :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     (tbool :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_annot,
   Gfun(External (EF_builtin "__builtin_annot"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_annot_intval,
   Gfun(External (EF_builtin "__builtin_annot_intval"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xint
                     cc_default)) ((tptr tschar) :: tint :: nil) tint
     cc_default)) ::
 (___builtin_membar,
   Gfun(External (EF_builtin "__builtin_membar"
                   (mksignature nil AST.Xvoid cc_default)) nil tvoid
     cc_default)) ::
 (___builtin_va_start,
   Gfun(External (EF_builtin "__builtin_va_start"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (___builtin_va_arg,
   Gfun(External (EF_builtin "__builtin_va_arg"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xvoid
                     cc_default)) ((tptr tvoid) :: tuint :: nil) tvoid
     cc_default)) ::
 (___builtin_va_copy,
   Gfun(External (EF_builtin "__builtin_va_copy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xvoid
                     cc_default)) ((tptr tvoid) :: (tptr tvoid) :: nil) tvoid
     cc_default)) ::
 (___builtin_va_end,
   Gfun(External (EF_builtin "__builtin_va_end"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (___builtin_unreachable,
   Gfun(External (EF_builtin "__builtin_unreachable"
                   (mksignature nil AST.Xvoid cc_default)) nil tvoid
     cc_default)) ::
 (___builtin_expect,
   Gfun(External (EF_builtin "__builtin_expect"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___builtin_fmax,
   Gfun(External (EF_builtin "__builtin_fmax"
                   (mksignature (AST.Xfloat :: AST.Xfloat :: nil) AST.Xfloat
                     cc_default)) (tdouble :: tdouble :: nil) tdouble
     cc_default)) ::
 (___builtin_fmin,
   Gfun(External (EF_builtin "__builtin_fmin"
                   (mksignature (AST.Xfloat :: AST.Xfloat :: nil) AST.Xfloat
                     cc_default)) (tdouble :: tdouble :: nil) tdouble
     cc_default)) ::
 (___builtin_fmadd,
   Gfun(External (EF_builtin "__builtin_fmadd"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fmsub,
   Gfun(External (EF_builtin "__builtin_fmsub"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fnmadd,
   Gfun(External (EF_builtin "__builtin_fnmadd"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fnmsub,
   Gfun(External (EF_builtin "__builtin_fnmsub"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_read16_reversed,
   Gfun(External (EF_builtin "__builtin_read16_reversed"
                   (mksignature (AST.Xptr :: nil) AST.Xint16unsigned
                     cc_default)) ((tptr tushort) :: nil) tushort
     cc_default)) ::
 (___builtin_read32_reversed,
   Gfun(External (EF_builtin "__builtin_read32_reversed"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tuint) :: nil) tuint cc_default)) ::
 (___builtin_write16_reversed,
   Gfun(External (EF_builtin "__builtin_write16_reversed"
                   (mksignature (AST.Xptr :: AST.Xint16unsigned :: nil)
                     AST.Xvoid cc_default))
     ((tptr tushort) :: tushort :: nil) tvoid cc_default)) ::
 (___builtin_write32_reversed,
   Gfun(External (EF_builtin "__builtin_write32_reversed"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xvoid
                     cc_default)) ((tptr tuint) :: tuint :: nil) tvoid
     cc_default)) ::
 (___builtin_debug,
   Gfun(External (EF_external "__builtin_debug"
                   (mksignature (AST.Xint :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     (tint :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_lpf2pInit, Gfun(Internal f_lpf2pInit)) ::
 (_lpf2pSetCutoffFreq, Gfun(Internal f_lpf2pSetCutoffFreq)) ::
 (_filterReset, Gfun(Internal f_filterReset)) :: nil).

Definition public_idents : list ident :=
(_filterReset :: _lpf2pSetCutoffFreq :: _lpf2pInit :: ___builtin_debug ::
 ___builtin_write32_reversed :: ___builtin_write16_reversed ::
 ___builtin_read32_reversed :: ___builtin_read16_reversed ::
 ___builtin_fnmsub :: ___builtin_fnmadd :: ___builtin_fmsub ::
 ___builtin_fmadd :: ___builtin_fmin :: ___builtin_fmax ::
 ___builtin_expect :: ___builtin_unreachable :: ___builtin_va_end ::
 ___builtin_va_copy :: ___builtin_va_arg :: ___builtin_va_start ::
 ___builtin_membar :: ___builtin_annot_intval :: ___builtin_annot ::
 ___builtin_sel :: ___builtin_memcpy_aligned :: ___builtin_sqrt ::
 ___builtin_fsqrt :: ___builtin_fabsf :: ___builtin_fabs ::
 ___builtin_ctzll :: ___builtin_ctzl :: ___builtin_ctz :: ___builtin_clzll ::
 ___builtin_clzl :: ___builtin_clz :: ___builtin_bswap16 ::
 ___builtin_bswap32 :: ___builtin_bswap :: ___builtin_bswap64 ::
 ___builtin_ais_annot :: ___compcert_i64_umulh :: ___compcert_i64_smulh ::
 ___compcert_i64_sar :: ___compcert_i64_shr :: ___compcert_i64_shl ::
 ___compcert_i64_umod :: ___compcert_i64_smod :: ___compcert_i64_udiv ::
 ___compcert_i64_sdiv :: ___compcert_i64_utof :: ___compcert_i64_stof ::
 ___compcert_i64_utod :: ___compcert_i64_stod :: ___compcert_i64_dtou ::
 ___compcert_i64_dtos :: ___compcert_va_composite ::
 ___compcert_va_float64 :: ___compcert_va_int64 :: ___compcert_va_int32 ::
 nil).

Definition prog : Csyntax.program := 
  mkprogram composites global_definitions public_idents _main Logic.I.


