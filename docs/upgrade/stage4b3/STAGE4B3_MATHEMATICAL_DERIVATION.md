# Mathematical Derivation

For a nonzero divisor D and dividend N, after k processed MSB-prefix bits define P_k=N>> (W-k), Q_k the quotient of P_k, and R_k the partial remainder. Trial T_k=2R_k+b_k. If T_k>=D then R_(k+1)=T_k-D and Q_(k+1)=2Q_k+1; otherwise R_(k+1)=T_k and Q_(k+1)=2Q_k. This preserves P_(k+1)=Q_(k+1)D+R_(k+1) and 0<=R_(k+1)<D. WIDTH+1 trial/remainder is sufficient for 2R+b <=2D-1. Q*D uses at least 2W bits. At k=W, P_W=N and Euclidean uniqueness gives Q=floor(N/D).
