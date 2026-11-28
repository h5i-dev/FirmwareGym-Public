#![no_std]

#[derive(Clone, Copy)]
pub struct State {
    pub words: [i32; 32],
}

pub struct Inputs {
    pub a: i32,
    pub b: i32,
    pub c: i32,
    pub d: i32,
    pub tick_ms: u32,
    pub len: u8,
    pub bytes: [u8; 64],
}

pub struct Outputs {
    pub a: i32,
    pub b: i32,
    pub c: i32,
    pub d: i32,
}

pub const INITIAL: State = State { words: [0; 32] };

fn reply(s: State, a: i32, b: i32, c: i32) -> (State, Outputs) {
    (s, Outputs { a, b, c, d: 0 })
}

pub fn encode_snapshot(state: &State) -> [u8; 256] {
    let mut bytes = [0u8; 256];
    let mut n = 0;
    while n < 32 {
        let raw = state.words[n].to_le_bytes();
        bytes[4 * n] = raw[0];
        bytes[4 * n + 1] = raw[1];
        bytes[4 * n + 2] = raw[2];
        bytes[4 * n + 3] = raw[3];
        n += 1;
    }
    bytes
}

pub fn decode_snapshot(bytes: &[u8; 256]) -> Option<State> {
    let mut words = [0i32; 32];
    let mut n = 0;
    while n < 32 {
        words[n] = i32::from_le_bytes([
            bytes[4 * n],
            bytes[4 * n + 1],
            bytes[4 * n + 2],
            bytes[4 * n + 3],
        ]);
        n += 1;
    }
    Some(State { words })
}

pub fn transition(state: &State, _input: &Inputs) -> (State, Outputs) {
    reply(*state, -1, 0, 0)
}
