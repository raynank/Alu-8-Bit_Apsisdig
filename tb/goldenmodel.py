"""Golden model ALU 8-bit dan generator satu vektor per opcode."""

from pathlib import Path


def golden(a, b, op):
    """Hitung (result, flags) untuk operand 0–255 dan opcode 0–7."""
    carry = overflow = 0
    if op == 0:  # ADD
        raw = a + b
        carry = raw >> 8
        # Operand bertanda sama, hasil bertanda berbeda dari A.
        overflow = bool(~(a ^ b) & (a ^ raw) & 0x80)
    elif op == 1:  # SUB
        raw = a - b
        carry = a >= b  # Tidak ada borrow.
        # Operand bertanda berbeda, hasil bertanda berbeda dari A.
        overflow = bool((a ^ b) & (a ^ raw) & 0x80)
    elif op == 2:  # AND
        raw = a & b
    elif op == 3:  # OR
        raw = a | b
    elif op == 4:  # XOR
        raw = a ^ b
    elif op == 5:  # NOT A
        raw = ~a
    elif op == 6:  # SHL A
        raw, carry = a << 1, a >> 7
    elif op == 7:  # SHR A
        raw, carry = a >> 1, a & 1
    else:
        raise ValueError("Opcode harus 0–7")

    result = raw & 0xFF
    flags = ((result == 0) << 3) | (carry << 2) | ((result >> 7) << 1) | overflow
    return result, flags


if __name__ == "__main__":
    cases = (
        (0x05, 0x03),  # ADD
        (0x80, 0x01),  # SUB
        (0xF0, 0x0F),  # AND
        (0x0C, 0x0A),  # OR
        (0x0C, 0x0A),  # XOR
        (0x00, 0x00),  # NOT A
        (0x80, 0x00),  # SHL A
        (0x05, 0x00),  # SHR A
    )
    path = Path(__file__).with_name("test_vectors_8_opcode.txt")
    with path.open("w", encoding="ascii", newline="\n") as vectors:
        for op, (a, b) in enumerate(cases):
            result, flags = golden(a, b, op)
            vectors.write(f"{a:02X} {b:02X} {op:X} {result:02X} {flags:X}\n")
    print(f"{len(cases)} vektor ditulis ke {path.name}")
