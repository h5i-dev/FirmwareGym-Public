import Firmware
import Spec
import Lean

open Aeneas Aeneas.Std Result firmware NorFlashSpec

theorem FirmwareGymProof (writes : List (I32 × I32)) (hBound : writes.length ≤ 32)
    (hKeys : ∀ entry ∈ writes, 0 ≤ entry.1.val ∧ entry.1.val < 16) :
    (boot erased >>= fun initial => writeAndReboot initial writes) =
      some (expectedWrites (List.replicate 16 none) writes) := by
  sorry
