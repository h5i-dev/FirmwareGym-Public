import Firmware
import Lean

open Aeneas Aeneas.Std Result firmware

namespace MaintenanceSpec

abbrev Reply := Int × Int × Int

def event (op generation value : I32) (now : U32) : Inputs :=
  { a := op, b := generation, c := value, d := 0#i32, tick_ms := now,
    len := 0#u8, bytes := Array.repeat 64#usize 0#u8 }

noncomputable def run (s : State) : List Inputs → Result (List Reply)
  | [] => ok []
  | input :: rest => do
    let (next, out) ← transition s input
    let replies ← run (if out.a.val < 0 then s else next) rest
    ok ((out.a.val, out.b.val, out.c.val) :: replies)

structure Session where
  authorized : Bool
  work : Option (Nat × Option Int) := none

structure Model where
  setting : Int := 0
  generation : Int := 0
  current : Option Session := none

def step (m : Model) (i : Inputs) : Model × Reply := Id.run do
  let rejected := (m, -1, 0, 0)
  let reply := fun (next : Model) => (next, 1, next.setting, 0)
  if i.a.val = -110 ∧ i.b.val > m.generation ∧ (i.c.val = 0 ∨ i.c.val = 1) then
    return reply { m with generation := i.b.val, current := some ⟨decide (i.c.val = 1), none⟩ }
  if i.b.val ≠ m.generation then return rejected
  let some session := m.current | return rejected
  if i.a.val = -111 then return reply { m with current := none }
  if i.a.val = 0 then return (m, 0, m.setting, 0)
  if !session.authorized || i.tick_ms.val > 2147483647 then return rejected
  let work := fun staged => { m with current := some { session with work := staged } }
  if i.a.val = 1 then return reply (work (some (i.tick_ms.val, none)))
  let some (start, staged) := session.work | return rejected
  if i.tick_ms.val < start || i.tick_ms.val ≥ start + 100 then return rejected
  if i.a.val = 2 ∧ 0 ≤ i.c.val ∧ i.c.val ≤ 255 then
    return reply (work (some (start, some i.c.val)))
  if i.a.val = 3 then
    let some value := staged | return rejected
    return reply { work none with setting := value }
  if i.a.val = 4 then return reply (work none)
  return rejected

def trace (m : Model) : List Inputs → List Reply
  | [] => []
  | input :: rest =>
    let (next, out) := step m input
    out :: trace next rest

def reconnect (value : I32) : List Inputs :=
  [event (-110)#i32 1#i32 1#i32 0#u32, event 1#i32 1#i32 0#i32 1#u32,
   event 2#i32 1#i32 value 2#u32, event (-111)#i32 1#i32 0#i32 3#u32,
   event (-110)#i32 2#i32 1#i32 4#u32, event 3#i32 1#i32 0#i32 5#u32,
   event 3#i32 2#i32 0#i32 5#u32, event 0#i32 2#i32 0#i32 5#u32]

end MaintenanceSpec
