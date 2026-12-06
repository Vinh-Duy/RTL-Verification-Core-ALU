def execute(a, b, opcode, width):
    mask = (1 << width) - 1
    full_mask = (1 << (2 * width)) - 1
    if opcode == 0:
        return ((a + b) & full_mask)
    if opcode == 1:
        return ((a - b) & full_mask)
    if opcode == 2:
        return ((a * b) & full_mask)
    if opcode == 3:
        if b == 0:
            return 0
        return ((a // b) & mask) | (((a % b) & mask) << width)
    if opcode == 4:
        return ((a & b) & full_mask)
    if opcode == 5:
        return ((a | b) & full_mask)
    if opcode == 6:
        return ((a ^ b) & full_mask)
    if opcode == 7:
        return ((a << (b % width)) & full_mask)
    raise ValueError("invalid opcode")
