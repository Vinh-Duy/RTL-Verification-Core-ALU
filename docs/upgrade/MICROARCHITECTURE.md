# Microarchitecture

The execution unit separates protocol control from datapath state:

```text
Request Ready/Valid
        |
        v
   [IDLE FSM] ---- fast operation ----> [RESPONSE]
        |
        +---- nonzero division ----> [DIVIDE] -> [RESPONSE]
                                          | restoring iterations
                                          v
                              remainder / quotient registers

Response Ready/Valid
```

The divider maintains `remainder`, `dividend`, `quotient`, and `division_count`. Each dividing cycle shifts the remainder and consumes the most-significant dividend bit. It compares a trial remainder against the divisor and optionally subtracts it. No `/` or `%` operator is used in the sequential divider datapath.

Reset is asynchronous, active low, and returns to IDLE. It flushes registered operands and any response.
