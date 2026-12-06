# Stage 4A Restoring Divider Mathematical Derivation

Let N be the WIDTH-bit dividend and D be a nonzero divisor. The RTL processes the dividend MSB to LSB. After k consumed dividend bits, it maintains:

- `remainder[WIDTH:0] = R_k`
- `quotient[WIDTH-1:0] = Q_k`, containing the k generated prefix bits in the low k positions
- `dividend =` remaining dividend bits, with the next input bit `b_k = dividend[WIDTH-1]`

Before each iteration, the RTL computes `trial = (R_k << 1) | b_k`, using enough width to hold at least `2*R_k+b_k`.

For a nonzero D, if `trial >= D`:

- `R_(k+1) = trial - D`
- `Q_(k+1)` prepends 1 by shift-left and appending 1.

Otherwise:

- `R_(k+1) = trial`
- `Q_(k+1)` prepends 0.

The restoring invariant is `P_k = Q_k*D + R_k`, where `P_k` is the k-bit processed prefix and `0 <= R_k < D`. Initially `P_0=0`, `Q_0=0`, `R_0=0`. The induction follows by `P_(k+1)=2P_k+b_k=2(Q_kD+R_k)+b_k=trial + Q_k*?` with the quotient-bit correction: if trial>=D, the generated quotient bit is 1 and `P_(k+1)=Q_(k+1)D+R_(k+1)`; otherwise the quotient bit is 0 and the same relation holds. After WIDTH iterations, `N=Q_W*D+R_W`, with the public result low bits equal to quotient and high bits equal to remainder.

RTL-specific width mapping: `remainder` and `trial` are WIDTH+1 bits, `quotient` and `dividend` are WIDTH bits, and `division_count` is 6 bits. The trial comparison and subtraction use no modulo wrap: remainder is bounded below D <= 2^WIDTH-1 and trial <= 2^WIDTH-1, so WIDTH+1 is sufficient. The public remainder occupies `resp_result[2*WIDTH-1:WIDTH]`; quotient occupies `[WIDTH-1:0]`.

D = 0 is a separate contract: no divider iteration starts and the low quotient and high remainder response is zero.
