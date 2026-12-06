# Sequential Arithmetic Proofs

Independent captured-operand BMC tasks check the execution-unit response payload for a fixed opcode. ADD/SUB/AND/OR/XOR/SHL passed depth 6 at widths 8/16/32. Divide-by-zero passed with an explicit `req_b==0` assumption at all widths. MUL remained TIMEOUT due solver complexity and has no bounded or unbounded sequential claim.
