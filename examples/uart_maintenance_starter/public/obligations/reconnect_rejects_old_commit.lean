import Firmware
import Spec
import Lean

open Aeneas Aeneas.Std Result firmware

theorem FirmwareGymProof (value : I32) (valid : 0 ≤ value.val ∧ value.val ≤ 255) :
    MaintenanceSpec.run INITIAL (MaintenanceSpec.reconnect value) =
      ok [(1,0,0), (1,0,0), (1,0,0), (1,0,0), (1,0,0), (-1,0,0), (-1,0,0), (0,0,0)] := by
  sorry
