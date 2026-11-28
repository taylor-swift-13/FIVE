# five-verify / 20261127T073833-10679dc6d8

Verification: failed

failed: rocq exit=1; lse Some ?v
      | Vlong _ => if Archi.ptr64 then Some ?v else None
      | Vptr _ _ => Some ?v
      | _ => None
      end
  | cast_case_i2i sz2 si2 =>
      match ?v with
      | Vint i => Some (Vint (cast_int_int sz2 si2 i))
      | _ => None
      end
  | cast_case_f2f =>
      match ?v with
      | Vfloat f => Some (Vfloat f)
      | _ => None
      end
  | cast_case_s2s =>
      match ?v with
      | Vsingle f => Some (Vsingle f)
      | _ => None
      end
  | cast_case_f2s =>
      match ?v with
      | Vfloat f => Some (Vsingle (Floats.Float.to_single f))
      | _ => None
      end
  | cast_case_s2f =>
      match ?v with
      | Vsingle f => Some (Vfloat (Floats.Float.of_single f))
      | _ => None
      end
  | cast_case_i2f si1 =>
      match ?v with
      | Vint i => Some (Vfloat (cast_int_float si1 i))
      | _ => None
      end
  | cast_case_i2s si1 =>
      match ?v with
      | Vint i => Some (Vsingle (cast_int_single si1 i))
      | _ => None
      end
  | cast_case_f2i sz2 si2 =>
      match ?v with
      | Vfloat f =>
          match cast_float_int si2 f with
          | Some i => Some (Vint (cast_int_int sz2 si2 i))
          | None => None
          end
      | _ => None
      end
  | cast_case_s2i sz2 si2 =>
      match ?v with
      | Vsingle f =>
          match cast_single_int si2 f with
          | Some i => Some (Vint (cast_int_int sz2 si2 i))
          | None => None
          end
      | _ => None
      end
  | cast_case_l2l =>
      match ?v with
      | Vlong n => Some (Vlong n)
      | _ => None
      end
  | cast_case_i2l si =>
      match ?v with
      | Vint n => Some (Vlong (cast_int_long si n))
      | _ => None
      end
  | cast_case_l2i sz si =>
      match ?v with
      | Vlong n =>
          Some (Vint (cast_int_int sz si (Int.repr (Int64.unsigned n))))
      | _ => None
      end
  | cast_case_l2f si1 =>
      match ?v with
      | Vlong i => Some (Vfloat (cast_long_float si1 i))
      | _ => None
      end
  | cast_case_l2s si1 =>
      match ?v with
      | Vlong i => Some (Vsingle (cast_long_single si1 i))
      | _ => None
      end
  | cast_case_f2l si2 =>
      match ?v with
      | Vfloat f =>
          match cast_float_long si2 f with
          | Some i => Some (Vlong i)
          | None => None
          end
      | _ => None
      end
  | cast_case_s2l si2 =>
      match ?v with
      | Vsingle f =>
          match cast_single_long si2 f with
          | Some i => Some (Vlong i)
          | None => None
          end
      | _ => None
      end
  | cast_case_i2bool =>
      match ?v with
      | Vint n =>
          Some (Vint (if Int.eq n Int.zero then Int.zero else Int.one))
      | Vptr b ofs =>
          if Archi.ptr64
          then None
          else
           if Mem.weak_valid_pointer m b (Ptrofs.unsigned ofs)
           then Some Vone
           else None
      | _ => None
      end
  | cast_case_l2bool =>
      match ?v with
      | Vlong n =>
          Some (Vint (if Int64.eq n Int64.zero then Int.zero else Int.one))
      | Vptr b ofs =>
          if negb Archi.ptr64
          then None
          else
           if Mem.weak_valid_pointer m b (Ptrofs.unsigned ofs)
           then Some Vone
           else None
      | _ => None
      end
  | cast_case_f2bool =>
      match ?v with
      | Vfloat f =>
          Some
            (Vint
               (if Floats.Float.cmp Ceq f Floats.Float.zero
                then Int.zero
                else Int.one))
      | _ => None
      end
  | cast_case_s2bool =>
      match ?v with
      | Vsingle f =>
          Some
            (Vint
               (if Floats.Float32.cmp Ceq f Floats.Float32.zero
                then Int.zero
                else Int.one))
      | _ => None
      end
  | cast_case_struct id1 id2 | cast_case_union id1 id2 =>
      match ?v with
      | Vptr _ _ => if ident_eq id1 id2 then Some ?v else None
      | _ => None
      end
  | cast_case_void => Some ?v
  | cast_case_default => None
  end".

; run=/home/yangfp/five/paparazzi/models/mean_i/rocq/report/evidence/proof-replay-20261127T073833744128/telemetry/20261127T073833-10679dc6d8/five-verify

Wall time: 29.356948 s

CPU tool time: 28.52 s

Observed tool-tree RSS peak: 612491264 bytes

Model tokens: unavailable; total=None

Measurement completeness: partial

run.json contains scope, input/output hashes, commands, token evidence and remaining obligations. metrics.json contains resource measurements and their limits.

Cost evidence audit: incomplete

- Tool replay is not a measured model-authoring stage

- Actual stage token receipt unavailable/incomplete

- Unidentified token source

- Token source has no receipt reference

- Missing/ambiguous captured usage receipt

- Aggregated token metrics incomplete

- Incorrect aggregate input_tokens

- Incorrect aggregate output_tokens

- Incorrect aggregate subset cached_input_tokens

- Incorrect aggregate subset reasoning_output_tokens

- Missing/invalid cost evidence: unsupported operand type(s) for +: 'NoneType' and 'NoneType'
