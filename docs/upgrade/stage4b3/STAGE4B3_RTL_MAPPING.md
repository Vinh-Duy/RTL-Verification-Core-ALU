# RTL Mapping

- `remainder`: R_k, WIDTH+1 bits
- `trial`: T_k=(R_k<<1)|dividend[WIDTH-1]
- `dividend`: remaining bits of N, shifted left by one iteration
- `quotient`: accumulated quotient prefix
- `division_count`: k, 0..WIDTH
- `op_b`: captured divisor D
- `op_a`: captured dividend N
- final low response: quotient
- final high response: remainder

An observed copy with only debug output ports preserved all RTL logic. No production RTL source was modified.
