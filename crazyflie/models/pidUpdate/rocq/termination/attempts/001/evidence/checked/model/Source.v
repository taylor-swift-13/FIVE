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
  Definition source_file := "/home/yangfp/five/crazyflie/models/pidUpdate/align/model/preprocessed.i".
End Info.

Definition __111 : ident := $"_111".
Definition __93 : ident := $"_93".
Definition __98 : ident := $"_98".
Definition ___FLOAT_BITS : ident := $"__FLOAT_BITS".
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
Definition ___f : ident := $"__f".
Definition ___i : ident := $"__i".
Definition ___u : ident := $"__u".
Definition _a1 : ident := $"a1".
Definition _a2 : ident := $"a2".
Definition _b0 : ident := $"b0".
Definition _b1 : ident := $"b1".
Definition _b2 : ident := $"b2".
Definition _constrain : ident := $"constrain".
Definition _dFilter : ident := $"dFilter".
Definition _delay_element_0 : ident := $"delay_element_0".
Definition _delay_element_1 : ident := $"delay_element_1".
Definition _delay_element_2 : ident := $"delay_element_2".
Definition _delta : ident := $"delta".
Definition _deriv : ident := $"deriv".
Definition _desired : ident := $"desired".
Definition _dt : ident := $"dt".
Definition _enableDFilter : ident := $"enableDFilter".
Definition _error : ident := $"error".
Definition _fmaxf : ident := $"fmaxf".
Definition _fminf : ident := $"fminf".
Definition _iLimit : ident := $"iLimit".
Definition _integ : ident := $"integ".
Definition _isYawAngle : ident := $"isYawAngle".
Definition _kd : ident := $"kd".
Definition _kff : ident := $"kff".
Definition _ki : ident := $"ki".
Definition _kp : ident := $"kp".
Definition _lpf2pApply : ident := $"lpf2pApply".
Definition _lpfData : ident := $"lpfData".
Definition _main : ident := $"main".
Definition _maxVal : ident := $"maxVal".
Definition _measured : ident := $"measured".
Definition _minVal : ident := $"minVal".
Definition _outD : ident := $"outD".
Definition _outFF : ident := $"outFF".
Definition _outI : ident := $"outI".
Definition _outP : ident := $"outP".
Definition _output : ident := $"output".
Definition _outputLimit : ident := $"outputLimit".
Definition _pid : ident := $"pid".
Definition _pidUpdate : ident := $"pidUpdate".
Definition _prevMeasured : ident := $"prevMeasured".
Definition _sample : ident := $"sample".
Definition _value : ident := $"value".
Definition _x : ident := $"x".
Definition _y : ident := $"y".

Definition f___FLOAT_BITS := {|
  fn_return := tuint;
  fn_callconv := cc_default;
  fn_params := ((___f, tfloat) :: nil);
  fn_vars := ((___u, (Tunion __111 noattr)) :: nil);
  fn_body :=
(Ssequence
  (Sdo (Eassign
         (Efield
           (Evalof (Evar ___u (Tunion __111 noattr)) (Tunion __111 noattr))
           ___f tfloat) (Evalof (Evar ___f tfloat) tfloat) tfloat))
  (Sreturn (Some (Evalof
                   (Efield
                     (Evalof (Evar ___u (Tunion __111 noattr))
                       (Tunion __111 noattr)) ___i tuint) tuint))))
|}.

Definition f_pidUpdate := {|
  fn_return := tfloat;
  fn_callconv := cc_default;
  fn_params := ((_pid, (tptr (Tstruct __98 noattr))) ::
                (_measured, tfloat) :: (_isYawAngle, tbool) :: nil);
  fn_vars := ((_output, tfloat) :: (_delta, tfloat) :: nil);
  fn_body :=
(Ssequence
  (Sdo (Eassign (Evar _output tfloat)
         (Eval (Vsingle (Float32.of_bits (Int.repr 0))) tfloat) tfloat))
  (Ssequence
    (Sdo (Eassign
           (Efield
             (Evalof
               (Ederef
                 (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                   (tptr (Tstruct __98 noattr))) (Tstruct __98 noattr))
               (Tstruct __98 noattr)) _error tfloat)
           (Ebinop Osub
             (Evalof
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                       (tptr (Tstruct __98 noattr))) (Tstruct __98 noattr))
                   (Tstruct __98 noattr)) _desired tfloat) tfloat)
             (Evalof (Evar _measured tfloat) tfloat) tfloat) tfloat))
    (Ssequence
      (Sifthenelse (Evalof (Evar _isYawAngle tbool) tbool)
        (Sifthenelse (Ebinop Ogt
                       (Evalof
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                 (tptr (Tstruct __98 noattr)))
                               (Tstruct __98 noattr)) (Tstruct __98 noattr))
                           _error tfloat) tfloat)
                       (Eval (Vsingle (Float32.of_bits (Int.repr 1127481344))) tfloat)
                       tint)
          (Sdo (Eassignop Osub
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                         (tptr (Tstruct __98 noattr))) (Tstruct __98 noattr))
                     (Tstruct __98 noattr)) _error tfloat)
                 (Eval (Vsingle (Float32.of_bits (Int.repr 1135869952))) tfloat)
                 tfloat tfloat))
          (Sifthenelse (Ebinop Olt
                         (Evalof
                           (Efield
                             (Evalof
                               (Ederef
                                 (Evalof
                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                   (tptr (Tstruct __98 noattr)))
                                 (Tstruct __98 noattr))
                               (Tstruct __98 noattr)) _error tfloat) tfloat)
                         (Eunop Oneg
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1127481344))) tfloat)
                           tfloat) tint)
            (Sdo (Eassignop Oadd
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                           (tptr (Tstruct __98 noattr)))
                         (Tstruct __98 noattr)) (Tstruct __98 noattr)) _error
                     tfloat)
                   (Eval (Vsingle (Float32.of_bits (Int.repr 1135869952))) tfloat)
                   tfloat tfloat))
            Sskip))
        Sskip)
      (Ssequence
        (Sdo (Eassign
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                       (tptr (Tstruct __98 noattr))) (Tstruct __98 noattr))
                   (Tstruct __98 noattr)) _outP tfloat)
               (Ebinop Omul
                 (Evalof
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                           (tptr (Tstruct __98 noattr)))
                         (Tstruct __98 noattr)) (Tstruct __98 noattr)) _kp
                     tfloat) tfloat)
                 (Evalof
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                           (tptr (Tstruct __98 noattr)))
                         (Tstruct __98 noattr)) (Tstruct __98 noattr)) _error
                     tfloat) tfloat) tfloat) tfloat))
        (Ssequence
          (Sdo (Eassignop Oadd (Evar _output tfloat)
                 (Evalof
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _pid (tptr (Tstruct __98 noattr)))
                           (tptr (Tstruct __98 noattr)))
                         (Tstruct __98 noattr)) (Tstruct __98 noattr)) _outP
                     tfloat) tfloat) tfloat tfloat))
          (Ssequence
            (Sdo (Eassign (Evar _delta tfloat)
                   (Eunop Oneg
                     (Ebinop Osub (Evalof (Evar _measured tfloat) tfloat)
                       (Evalof
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                 (tptr (Tstruct __98 noattr)))
                               (Tstruct __98 noattr)) (Tstruct __98 noattr))
                           _prevMeasured tfloat) tfloat) tfloat) tfloat)
                   tfloat))
            (Ssequence
              (Sifthenelse (Evalof (Evar _isYawAngle tbool) tbool)
                (Sifthenelse (Ebinop Ogt (Evalof (Evar _delta tfloat) tfloat)
                               (Eval (Vsingle (Float32.of_bits (Int.repr 1127481344))) tfloat)
                               tint)
                  (Sdo (Eassignop Osub (Evar _delta tfloat)
                         (Eval (Vsingle (Float32.of_bits (Int.repr 1135869952))) tfloat)
                         tfloat tfloat))
                  (Sifthenelse (Ebinop Olt
                                 (Evalof (Evar _delta tfloat) tfloat)
                                 (Eunop Oneg
                                   (Eval (Vsingle (Float32.of_bits (Int.repr 1127481344))) tfloat)
                                   tfloat) tint)
                    (Sdo (Eassignop Oadd (Evar _delta tfloat)
                           (Eval (Vsingle (Float32.of_bits (Int.repr 1135869952))) tfloat)
                           tfloat tfloat))
                    Sskip))
                Sskip)
              (Ssequence
                (Sifthenelse (Evalof
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _enableDFilter
                                 tbool) tbool)
                  (Sdo (Eassign
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                 (tptr (Tstruct __98 noattr)))
                               (Tstruct __98 noattr)) (Tstruct __98 noattr))
                           _deriv tfloat)
                         (Ecall
                           (Evalof
                             (Evar _lpf2pApply (Tfunction
                                                 ((tptr (Tstruct __93 noattr)) ::
                                                  tfloat :: nil) tfloat
                                                 cc_default))
                             (Tfunction
                               ((tptr (Tstruct __93 noattr)) :: tfloat ::
                                nil) tfloat cc_default))
                           (Econs
                             (Eaddrof
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _dFilter
                                 (Tstruct __93 noattr))
                               (tptr (Tstruct __93 noattr)))
                             (Econs
                               (Ebinop Odiv
                                 (Evalof (Evar _delta tfloat) tfloat)
                                 (Evalof
                                   (Efield
                                     (Evalof
                                       (Ederef
                                         (Evalof
                                           (Evar _pid (tptr (Tstruct __98 noattr)))
                                           (tptr (Tstruct __98 noattr)))
                                         (Tstruct __98 noattr))
                                       (Tstruct __98 noattr)) _dt tfloat)
                                   tfloat) tfloat) Enil)) tfloat) tfloat))
                  (Sdo (Eassign
                         (Efield
                           (Evalof
                             (Ederef
                               (Evalof
                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                 (tptr (Tstruct __98 noattr)))
                               (Tstruct __98 noattr)) (Tstruct __98 noattr))
                           _deriv tfloat)
                         (Ebinop Odiv (Evalof (Evar _delta tfloat) tfloat)
                           (Evalof
                             (Efield
                               (Evalof
                                 (Ederef
                                   (Evalof
                                     (Evar _pid (tptr (Tstruct __98 noattr)))
                                     (tptr (Tstruct __98 noattr)))
                                   (Tstruct __98 noattr))
                                 (Tstruct __98 noattr)) _dt tfloat) tfloat)
                           tfloat) tfloat)))
                (Ssequence
                  (Sifthenelse (Ebinop Ogt
                                 (Ebinop Oand
                                   (Ecall
                                     (Evalof
                                       (Evar ___FLOAT_BITS (Tfunction
                                                             (tfloat :: nil)
                                                             tuint
                                                             cc_default))
                                       (Tfunction (tfloat :: nil) tuint
                                         cc_default))
                                     (Econs
                                       (Evalof
                                         (Efield
                                           (Evalof
                                             (Ederef
                                               (Evalof
                                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                                 (tptr (Tstruct __98 noattr)))
                                               (Tstruct __98 noattr))
                                             (Tstruct __98 noattr)) _deriv
                                           tfloat) tfloat) Enil) tuint)
                                   (Eval (Vint (Int.repr 2147483647)) tint)
                                   tuint)
                                 (Eval (Vint (Int.repr 2139095040)) tint)
                                 tint)
                    (Sdo (Eassign
                           (Efield
                             (Evalof
                               (Ederef
                                 (Evalof
                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                   (tptr (Tstruct __98 noattr)))
                                 (Tstruct __98 noattr))
                               (Tstruct __98 noattr)) _deriv tfloat)
                           (Eval (Vint (Int.repr 0)) tint) tfloat))
                    Sskip)
                  (Ssequence
                    (Sdo (Eassign
                           (Efield
                             (Evalof
                               (Ederef
                                 (Evalof
                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                   (tptr (Tstruct __98 noattr)))
                                 (Tstruct __98 noattr))
                               (Tstruct __98 noattr)) _outD tfloat)
                           (Ebinop Omul
                             (Evalof
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _kd tfloat) tfloat)
                             (Evalof
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _deriv tfloat)
                               tfloat) tfloat) tfloat))
                    (Ssequence
                      (Sdo (Eassignop Oadd (Evar _output tfloat)
                             (Evalof
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _outD tfloat)
                               tfloat) tfloat tfloat))
                      (Ssequence
                        (Sdo (Eassignop Oadd
                               (Efield
                                 (Evalof
                                   (Ederef
                                     (Evalof
                                       (Evar _pid (tptr (Tstruct __98 noattr)))
                                       (tptr (Tstruct __98 noattr)))
                                     (Tstruct __98 noattr))
                                   (Tstruct __98 noattr)) _integ tfloat)
                               (Ebinop Omul
                                 (Evalof
                                   (Efield
                                     (Evalof
                                       (Ederef
                                         (Evalof
                                           (Evar _pid (tptr (Tstruct __98 noattr)))
                                           (tptr (Tstruct __98 noattr)))
                                         (Tstruct __98 noattr))
                                       (Tstruct __98 noattr)) _error tfloat)
                                   tfloat)
                                 (Evalof
                                   (Efield
                                     (Evalof
                                       (Ederef
                                         (Evalof
                                           (Evar _pid (tptr (Tstruct __98 noattr)))
                                           (tptr (Tstruct __98 noattr)))
                                         (Tstruct __98 noattr))
                                       (Tstruct __98 noattr)) _dt tfloat)
                                   tfloat) tfloat) tfloat tfloat))
                        (Ssequence
                          (Sifthenelse (Ebinop One
                                         (Evalof
                                           (Efield
                                             (Evalof
                                               (Ederef
                                                 (Evalof
                                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                                   (tptr (Tstruct __98 noattr)))
                                                 (Tstruct __98 noattr))
                                               (Tstruct __98 noattr)) _iLimit
                                             tfloat) tfloat)
                                         (Eval (Vint (Int.repr 0)) tint)
                                         tint)
                            (Sdo (Eassign
                                   (Efield
                                     (Evalof
                                       (Ederef
                                         (Evalof
                                           (Evar _pid (tptr (Tstruct __98 noattr)))
                                           (tptr (Tstruct __98 noattr)))
                                         (Tstruct __98 noattr))
                                       (Tstruct __98 noattr)) _integ tfloat)
                                   (Ecall
                                     (Evalof
                                       (Evar _constrain (Tfunction
                                                          (tfloat ::
                                                           tfloat ::
                                                           tfloat :: nil)
                                                          tfloat cc_default))
                                       (Tfunction
                                         (tfloat :: tfloat :: tfloat :: nil)
                                         tfloat cc_default))
                                     (Econs
                                       (Evalof
                                         (Efield
                                           (Evalof
                                             (Ederef
                                               (Evalof
                                                 (Evar _pid (tptr (Tstruct __98 noattr)))
                                                 (tptr (Tstruct __98 noattr)))
                                               (Tstruct __98 noattr))
                                             (Tstruct __98 noattr)) _integ
                                           tfloat) tfloat)
                                       (Econs
                                         (Eunop Oneg
                                           (Evalof
                                             (Efield
                                               (Evalof
                                                 (Ederef
                                                   (Evalof
                                                     (Evar _pid (tptr (Tstruct __98 noattr)))
                                                     (tptr (Tstruct __98 noattr)))
                                                   (Tstruct __98 noattr))
                                                 (Tstruct __98 noattr))
                                               _iLimit tfloat) tfloat)
                                           tfloat)
                                         (Econs
                                           (Evalof
                                             (Efield
                                               (Evalof
                                                 (Ederef
                                                   (Evalof
                                                     (Evar _pid (tptr (Tstruct __98 noattr)))
                                                     (tptr (Tstruct __98 noattr)))
                                                   (Tstruct __98 noattr))
                                                 (Tstruct __98 noattr))
                                               _iLimit tfloat) tfloat) Enil)))
                                     tfloat) tfloat))
                            Sskip)
                          (Ssequence
                            (Sdo (Eassign
                                   (Efield
                                     (Evalof
                                       (Ederef
                                         (Evalof
                                           (Evar _pid (tptr (Tstruct __98 noattr)))
                                           (tptr (Tstruct __98 noattr)))
                                         (Tstruct __98 noattr))
                                       (Tstruct __98 noattr)) _outI tfloat)
                                   (Ebinop Omul
                                     (Evalof
                                       (Efield
                                         (Evalof
                                           (Ederef
                                             (Evalof
                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                               (tptr (Tstruct __98 noattr)))
                                             (Tstruct __98 noattr))
                                           (Tstruct __98 noattr)) _ki tfloat)
                                       tfloat)
                                     (Evalof
                                       (Efield
                                         (Evalof
                                           (Ederef
                                             (Evalof
                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                               (tptr (Tstruct __98 noattr)))
                                             (Tstruct __98 noattr))
                                           (Tstruct __98 noattr)) _integ
                                         tfloat) tfloat) tfloat) tfloat))
                            (Ssequence
                              (Sdo (Eassignop Oadd (Evar _output tfloat)
                                     (Evalof
                                       (Efield
                                         (Evalof
                                           (Ederef
                                             (Evalof
                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                               (tptr (Tstruct __98 noattr)))
                                             (Tstruct __98 noattr))
                                           (Tstruct __98 noattr)) _outI
                                         tfloat) tfloat) tfloat tfloat))
                              (Ssequence
                                (Sdo (Eassign
                                       (Efield
                                         (Evalof
                                           (Ederef
                                             (Evalof
                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                               (tptr (Tstruct __98 noattr)))
                                             (Tstruct __98 noattr))
                                           (Tstruct __98 noattr)) _outFF
                                         tfloat)
                                       (Ebinop Omul
                                         (Evalof
                                           (Efield
                                             (Evalof
                                               (Ederef
                                                 (Evalof
                                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                                   (tptr (Tstruct __98 noattr)))
                                                 (Tstruct __98 noattr))
                                               (Tstruct __98 noattr)) _kff
                                             tfloat) tfloat)
                                         (Evalof
                                           (Efield
                                             (Evalof
                                               (Ederef
                                                 (Evalof
                                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                                   (tptr (Tstruct __98 noattr)))
                                                 (Tstruct __98 noattr))
                                               (Tstruct __98 noattr))
                                             _desired tfloat) tfloat) tfloat)
                                       tfloat))
                                (Ssequence
                                  (Sdo (Eassignop Oadd (Evar _output tfloat)
                                         (Evalof
                                           (Efield
                                             (Evalof
                                               (Ederef
                                                 (Evalof
                                                   (Evar _pid (tptr (Tstruct __98 noattr)))
                                                   (tptr (Tstruct __98 noattr)))
                                                 (Tstruct __98 noattr))
                                               (Tstruct __98 noattr)) _outFF
                                             tfloat) tfloat) tfloat tfloat))
                                  (Ssequence
                                    (Sifthenelse (Ebinop One
                                                   (Evalof
                                                     (Efield
                                                       (Evalof
                                                         (Ederef
                                                           (Evalof
                                                             (Evar _pid (tptr (Tstruct __98 noattr)))
                                                             (tptr (Tstruct __98 noattr)))
                                                           (Tstruct __98 noattr))
                                                         (Tstruct __98 noattr))
                                                       _outputLimit tfloat)
                                                     tfloat)
                                                   (Eval (Vint (Int.repr 0)) tint)
                                                   tint)
                                      (Sdo (Eassign (Evar _output tfloat)
                                             (Ecall
                                               (Evalof
                                                 (Evar _constrain (Tfunction
                                                                    (tfloat ::
                                                                    tfloat ::
                                                                    tfloat ::
                                                                    nil)
                                                                    tfloat
                                                                    cc_default))
                                                 (Tfunction
                                                   (tfloat :: tfloat ::
                                                    tfloat :: nil) tfloat
                                                   cc_default))
                                               (Econs
                                                 (Evalof
                                                   (Evar _output tfloat)
                                                   tfloat)
                                                 (Econs
                                                   (Eunop Oneg
                                                     (Evalof
                                                       (Efield
                                                         (Evalof
                                                           (Ederef
                                                             (Evalof
                                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                                               (tptr (Tstruct __98 noattr)))
                                                             (Tstruct __98 noattr))
                                                           (Tstruct __98 noattr))
                                                         _outputLimit tfloat)
                                                       tfloat) tfloat)
                                                   (Econs
                                                     (Evalof
                                                       (Efield
                                                         (Evalof
                                                           (Ederef
                                                             (Evalof
                                                               (Evar _pid (tptr (Tstruct __98 noattr)))
                                                               (tptr (Tstruct __98 noattr)))
                                                             (Tstruct __98 noattr))
                                                           (Tstruct __98 noattr))
                                                         _outputLimit tfloat)
                                                       tfloat) Enil)))
                                               tfloat) tfloat))
                                      Sskip)
                                    (Ssequence
                                      (Sdo (Eassign
                                             (Efield
                                               (Evalof
                                                 (Ederef
                                                   (Evalof
                                                     (Evar _pid (tptr (Tstruct __98 noattr)))
                                                     (tptr (Tstruct __98 noattr)))
                                                   (Tstruct __98 noattr))
                                                 (Tstruct __98 noattr))
                                               _prevMeasured tfloat)
                                             (Evalof (Evar _measured tfloat)
                                               tfloat) tfloat))
                                      (Sreturn (Some (Evalof
                                                       (Evar _output tfloat)
                                                       tfloat))))))))))))))))))))))
|}.

Definition f_lpf2pApply := {|
  fn_return := tfloat;
  fn_callconv := cc_default;
  fn_params := ((_lpfData, (tptr (Tstruct __93 noattr))) ::
                (_sample, tfloat) :: nil);
  fn_vars := ((_delay_element_0, tfloat) :: (_output, tfloat) :: nil);
  fn_body :=
(Ssequence
  (Sdo (Eassign (Evar _delay_element_0 tfloat)
         (Ebinop Osub
           (Ebinop Osub (Evalof (Evar _sample tfloat) tfloat)
             (Ebinop Omul
               (Evalof
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                         (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                     (Tstruct __93 noattr)) _delay_element_1 tfloat) tfloat)
               (Evalof
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                         (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                     (Tstruct __93 noattr)) _a1 tfloat) tfloat) tfloat)
             tfloat)
           (Ebinop Omul
             (Evalof
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                       (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                   (Tstruct __93 noattr)) _delay_element_2 tfloat) tfloat)
             (Evalof
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                       (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                   (Tstruct __93 noattr)) _a2 tfloat) tfloat) tfloat) tfloat)
         tfloat))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Ebinop Olt
                     (Ebinop Oand
                       (Ecall
                         (Evalof
                           (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil)
                                                 tuint cc_default))
                           (Tfunction (tfloat :: nil) tuint cc_default))
                         (Econs
                           (Evalof (Evar _delay_element_0 tfloat) tfloat)
                           Enil) tuint)
                       (Eval (Vint (Int.repr 2147483647)) tint) tuint)
                     (Eval (Vint (Int.repr 2139095040)) tint) tint) tint)
      (Sdo (Eassign (Evar _delay_element_0 tfloat)
             (Evalof (Evar _sample tfloat) tfloat) tfloat))
      Sskip)
    (Ssequence
      (Sdo (Eassign (Evar _output tfloat)
             (Ebinop Oadd
               (Ebinop Oadd
                 (Ebinop Omul (Evalof (Evar _delay_element_0 tfloat) tfloat)
                   (Evalof
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b0
                       tfloat) tfloat) tfloat)
                 (Ebinop Omul
                   (Evalof
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr))
                       _delay_element_1 tfloat) tfloat)
                   (Evalof
                     (Efield
                       (Evalof
                         (Ederef
                           (Evalof
                             (Evar _lpfData (tptr (Tstruct __93 noattr)))
                             (tptr (Tstruct __93 noattr)))
                           (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b1
                       tfloat) tfloat) tfloat) tfloat)
               (Ebinop Omul
                 (Evalof
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                           (tptr (Tstruct __93 noattr)))
                         (Tstruct __93 noattr)) (Tstruct __93 noattr))
                     _delay_element_2 tfloat) tfloat)
                 (Evalof
                   (Efield
                     (Evalof
                       (Ederef
                         (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                           (tptr (Tstruct __93 noattr)))
                         (Tstruct __93 noattr)) (Tstruct __93 noattr)) _b2
                     tfloat) tfloat) tfloat) tfloat) tfloat))
      (Ssequence
        (Sdo (Eassign
               (Efield
                 (Evalof
                   (Ederef
                     (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                       (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                   (Tstruct __93 noattr)) _delay_element_2 tfloat)
               (Evalof
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                         (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                     (Tstruct __93 noattr)) _delay_element_1 tfloat) tfloat)
               tfloat))
        (Ssequence
          (Sdo (Eassign
                 (Efield
                   (Evalof
                     (Ederef
                       (Evalof (Evar _lpfData (tptr (Tstruct __93 noattr)))
                         (tptr (Tstruct __93 noattr))) (Tstruct __93 noattr))
                     (Tstruct __93 noattr)) _delay_element_1 tfloat)
                 (Evalof (Evar _delay_element_0 tfloat) tfloat) tfloat))
          (Sreturn (Some (Evalof (Evar _output tfloat) tfloat))))))))
|}.

Definition f_constrain := {|
  fn_return := tfloat;
  fn_callconv := cc_default;
  fn_params := ((_value, tfloat) :: (_minVal, tfloat) :: (_maxVal, tfloat) ::
                nil);
  fn_vars := nil;
  fn_body :=
(Sreturn (Some (Ecall
                 (Evalof
                   (Evar _fminf (Tfunction (tfloat :: tfloat :: nil) tfloat
                                  cc_default))
                   (Tfunction (tfloat :: tfloat :: nil) tfloat cc_default))
                 (Econs (Evalof (Evar _maxVal tfloat) tfloat)
                   (Econs
                     (Ecall
                       (Evalof
                         (Evar _fmaxf (Tfunction (tfloat :: tfloat :: nil)
                                        tfloat cc_default))
                         (Tfunction (tfloat :: tfloat :: nil) tfloat
                           cc_default))
                       (Econs (Evalof (Evar _minVal tfloat) tfloat)
                         (Econs (Evalof (Evar _value tfloat) tfloat) Enil))
                       tfloat) Enil)) tfloat)))
|}.

Definition f_fmaxf := {|
  fn_return := tfloat;
  fn_callconv := cc_default;
  fn_params := ((_x, tfloat) :: (_y, tfloat) :: nil);
  fn_vars := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oand
                   (Ecall
                     (Evalof
                       (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil) tuint
                                             cc_default))
                       (Tfunction (tfloat :: nil) tuint cc_default))
                     (Econs (Evalof (Evar _x tfloat) tfloat) Enil) tuint)
                   (Eval (Vint (Int.repr 2147483647)) tint) tuint)
                 (Eval (Vint (Int.repr 2139095040)) tint) tint)
    (Sreturn (Some (Evalof (Evar _y tfloat) tfloat)))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oand
                     (Ecall
                       (Evalof
                         (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil) tuint
                                               cc_default))
                         (Tfunction (tfloat :: nil) tuint cc_default))
                       (Econs (Evalof (Evar _y tfloat) tfloat) Enil) tuint)
                     (Eval (Vint (Int.repr 2147483647)) tint) tuint)
                   (Eval (Vint (Int.repr 2139095040)) tint) tint)
      (Sreturn (Some (Evalof (Evar _x tfloat) tfloat)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Ecast
                       (Ebinop Oshr
                         (Ecall
                           (Evalof
                             (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil)
                                                   tuint cc_default))
                             (Tfunction (tfloat :: nil) tuint cc_default))
                           (Econs (Evalof (Evar _x tfloat) tfloat) Enil)
                           tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                       tint)
                     (Ecast
                       (Ebinop Oshr
                         (Ecall
                           (Evalof
                             (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil)
                                                   tuint cc_default))
                             (Tfunction (tfloat :: nil) tuint cc_default))
                           (Econs (Evalof (Evar _y tfloat) tfloat) Enil)
                           tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                       tint) tint)
        (Sreturn (Some (Econdition
                         (Ecast
                           (Ebinop Oshr
                             (Ecall
                               (Evalof
                                 (Evar ___FLOAT_BITS (Tfunction
                                                       (tfloat :: nil) tuint
                                                       cc_default))
                                 (Tfunction (tfloat :: nil) tuint cc_default))
                               (Econs (Evalof (Evar _x tfloat) tfloat) Enil)
                               tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                           tint) (Evalof (Evar _y tfloat) tfloat)
                         (Evalof (Evar _x tfloat) tfloat) tfloat)))
        Sskip)
      (Sreturn (Some (Econdition
                       (Ebinop Olt (Evalof (Evar _x tfloat) tfloat)
                         (Evalof (Evar _y tfloat) tfloat) tint)
                       (Evalof (Evar _y tfloat) tfloat)
                       (Evalof (Evar _x tfloat) tfloat) tfloat))))))
|}.

Definition f_fminf := {|
  fn_return := tfloat;
  fn_callconv := cc_default;
  fn_params := ((_x, tfloat) :: (_y, tfloat) :: nil);
  fn_vars := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oand
                   (Ecall
                     (Evalof
                       (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil) tuint
                                             cc_default))
                       (Tfunction (tfloat :: nil) tuint cc_default))
                     (Econs (Evalof (Evar _x tfloat) tfloat) Enil) tuint)
                   (Eval (Vint (Int.repr 2147483647)) tint) tuint)
                 (Eval (Vint (Int.repr 2139095040)) tint) tint)
    (Sreturn (Some (Evalof (Evar _y tfloat) tfloat)))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oand
                     (Ecall
                       (Evalof
                         (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil) tuint
                                               cc_default))
                         (Tfunction (tfloat :: nil) tuint cc_default))
                       (Econs (Evalof (Evar _y tfloat) tfloat) Enil) tuint)
                     (Eval (Vint (Int.repr 2147483647)) tint) tuint)
                   (Eval (Vint (Int.repr 2139095040)) tint) tint)
      (Sreturn (Some (Evalof (Evar _x tfloat) tfloat)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Ecast
                       (Ebinop Oshr
                         (Ecall
                           (Evalof
                             (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil)
                                                   tuint cc_default))
                             (Tfunction (tfloat :: nil) tuint cc_default))
                           (Econs (Evalof (Evar _x tfloat) tfloat) Enil)
                           tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                       tint)
                     (Ecast
                       (Ebinop Oshr
                         (Ecall
                           (Evalof
                             (Evar ___FLOAT_BITS (Tfunction (tfloat :: nil)
                                                   tuint cc_default))
                             (Tfunction (tfloat :: nil) tuint cc_default))
                           (Econs (Evalof (Evar _y tfloat) tfloat) Enil)
                           tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                       tint) tint)
        (Sreturn (Some (Econdition
                         (Ecast
                           (Ebinop Oshr
                             (Ecall
                               (Evalof
                                 (Evar ___FLOAT_BITS (Tfunction
                                                       (tfloat :: nil) tuint
                                                       cc_default))
                                 (Tfunction (tfloat :: nil) tuint cc_default))
                               (Econs (Evalof (Evar _x tfloat) tfloat) Enil)
                               tuint) (Eval (Vint (Int.repr 31)) tint) tuint)
                           tint) (Evalof (Evar _x tfloat) tfloat)
                         (Evalof (Evar _y tfloat) tfloat) tfloat)))
        Sskip)
      (Sreturn (Some (Econdition
                       (Ebinop Olt (Evalof (Evar _x tfloat) tfloat)
                         (Evalof (Evar _y tfloat) tfloat) tint)
                       (Evalof (Evar _x tfloat) tfloat)
                       (Evalof (Evar _y tfloat) tfloat) tfloat))))))
|}.

Definition composites : list composite_definition :=
(Composite __93 Struct
   (Member_plain _a1 tfloat :: Member_plain _a2 tfloat ::
    Member_plain _b0 tfloat :: Member_plain _b1 tfloat ::
    Member_plain _b2 tfloat :: Member_plain _delay_element_1 tfloat ::
    Member_plain _delay_element_2 tfloat :: nil)
   noattr ::
 Composite __98 Struct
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
   noattr ::
 Composite __111 Union
   (Member_plain ___f tfloat :: Member_plain ___i tuint :: nil)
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
 (___FLOAT_BITS, Gfun(Internal f___FLOAT_BITS)) ::
 (_pidUpdate, Gfun(Internal f_pidUpdate)) ::
 (_lpf2pApply, Gfun(Internal f_lpf2pApply)) ::
 (_constrain, Gfun(Internal f_constrain)) ::
 (_fmaxf, Gfun(Internal f_fmaxf)) :: (_fminf, Gfun(Internal f_fminf)) :: nil).

Definition public_idents : list ident :=
(_fminf :: _fmaxf :: _constrain :: _lpf2pApply :: _pidUpdate ::
 ___builtin_debug :: ___builtin_write32_reversed ::
 ___builtin_write16_reversed :: ___builtin_read32_reversed ::
 ___builtin_read16_reversed :: ___builtin_fnmsub :: ___builtin_fnmadd ::
 ___builtin_fmsub :: ___builtin_fmadd :: ___builtin_fmin ::
 ___builtin_fmax :: ___builtin_expect :: ___builtin_unreachable ::
 ___builtin_va_end :: ___builtin_va_copy :: ___builtin_va_arg ::
 ___builtin_va_start :: ___builtin_membar :: ___builtin_annot_intval ::
 ___builtin_annot :: ___builtin_sel :: ___builtin_memcpy_aligned ::
 ___builtin_sqrt :: ___builtin_fsqrt :: ___builtin_fabsf ::
 ___builtin_fabs :: ___builtin_ctzll :: ___builtin_ctzl :: ___builtin_ctz ::
 ___builtin_clzll :: ___builtin_clzl :: ___builtin_clz ::
 ___builtin_bswap16 :: ___builtin_bswap32 :: ___builtin_bswap ::
 ___builtin_bswap64 :: ___builtin_ais_annot :: ___compcert_i64_umulh ::
 ___compcert_i64_smulh :: ___compcert_i64_sar :: ___compcert_i64_shr ::
 ___compcert_i64_shl :: ___compcert_i64_umod :: ___compcert_i64_smod ::
 ___compcert_i64_udiv :: ___compcert_i64_sdiv :: ___compcert_i64_utof ::
 ___compcert_i64_stof :: ___compcert_i64_utod :: ___compcert_i64_stod ::
 ___compcert_i64_dtou :: ___compcert_i64_dtos :: ___compcert_va_composite ::
 ___compcert_va_float64 :: ___compcert_va_int64 :: ___compcert_va_int32 ::
 nil).

Definition prog : Csyntax.program := 
  mkprogram composites global_definitions public_idents _main Logic.I.


