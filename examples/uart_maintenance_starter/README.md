# UART Maintenance Session

A service technician adjusts a setting over a framed UART gateway. h5i `Link`
separates connections on the shared byte stream, including a new OPEN without a
preceding CLOSE. The trusted gateway supplies authentication and the evaluator
assigns a fresh generation on each connection, even when the wire-level ID is
reused. The grader models the UART stream in Renode. Authentication and
physical UART timing are outside the candidate interface.

Clients send `POST /command` through the real h5i HTTP handler. The body is two bytes. The first is the ASCII operation number,
the second is the value for Stage and is ignored otherwise. A frame may be split
across receives. The link drops partial commands on replacement or close.

| Operation `a` | Meaning | Successful reply `(a,b,c)` |
|---|---|---|
| `-110` | Trusted OPEN, with `c = 1` for authenticated and 0 otherwise | `(1,setting,0)` |
| `-111` | Trusted CLOSE | `(1,setting,0)` |
| `0` | Read the applied setting, including on an unauthenticated connection | `(0,setting,0)` |
| `1` | Begin or replace a maintenance transaction | `(1,setting,0)` |
| `2` | Stage `c`, an unsigned byte value | `(1,setting,0)` |
| `3` | Apply the staged setting and end the transaction | `(1,setting,0)` |
| `4` | Cancel the transaction | `(1,setting,0)` |

In all operations `b` is the trusted generation. OPEN must advance the latest
generation. Other operations require the active generation. Begin, Stage, Apply,
and Cancel require authentication. Stage, Apply, and Cancel require an open
transaction before its deadline. At exactly 100 ms after Begin it expires.
Stage does not extend its lifetime. Apply requires a staged value. Rejections
return `(-1,0,0)` and leave the state unchanged. Opening or closing a connection
does not change the applied setting. It discards the transaction. The setting
starts at zero and survives connection changes within the powered device.
The trusted clock is monotonic and bounded by 2,147,483,647 ms.
The workload uses at most 2,147,483,647 distinct connection generations.

Submit `src/lib.rs` and `proofs/Submission.lean`. Stable state transitions are
executed through h5i `DeviceEngine` and re-extracted for the same Cortex-M
target by the Lean grader. The fixed contracts cover old commits on reconnect
and trace refinement across trusted events and commands.

The evaluator sends the command bytes through h5i `Link` and decodes the
replies sent over that connection. Authentication is associated with the
trusted OPEN event, independently of any command bytes supplied by the client.

## Try the sample

FirmwareGym L4 task ID `h5i-uart-maintenance`. The [public Renode scenario](public/simulation.yaml)
shows a technician staging a value, reconnecting with the same wire ID, and
trying to apply the old transaction. It then exercises a valid transaction on
the new connection.

Implement the Rust interface in [starter/src/lib.rs](starter/src/lib.rs) and fill
in the [proof template](proofs/Submission.lean). The two [fixed obligations](public/obligations)
cover a reconnect example and arbitrary command histories. With hosted access,
submit the Rust and Lean files together under this task ID. The evaluator
reports the individual proofs, Renode checks, instruction counts, RAM, peak
stack, and binary size. See the [API guide](../../docs/API.md).
