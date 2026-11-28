import Firmware
import Spec
import Lean

namespace FirmwareGymSubmission

section

open Aeneas Aeneas.Std Result firmware

theorem maintenance_matches_connection_history (history : List Inputs) :
    MaintenanceSpec.run INITIAL history = ok (MaintenanceSpec.trace {} history) := by
  sorry
end

section

open Aeneas Aeneas.Std Result firmware

theorem reconnect_rejects_old_commit (value : I32) (valid : 0 ≤ value.val ∧ value.val ≤ 255) :
    MaintenanceSpec.run INITIAL (MaintenanceSpec.reconnect value) =
      ok [(1,0,0), (1,0,0), (1,0,0), (1,0,0), (1,0,0), (-1,0,0), (-1,0,0), (0,0,0)] := by
  sorry
end

end FirmwareGymSubmission
