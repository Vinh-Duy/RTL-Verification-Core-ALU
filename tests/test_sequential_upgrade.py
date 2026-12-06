import unittest

from verification.sequential_model import execute


class SequentialUpgradeTests(unittest.TestCase):
    def test_width_corner_cases(self):
        for width in (8, 16, 32):
            maximum = (1 << width) - 1
            self.assertEqual(execute(maximum, 1, 0, width), maximum + 1)
            self.assertEqual(execute(0, 1, 1, width), ((0 - 1) & ((1 << (2 * width)) - 1)))
            self.assertEqual(execute(maximum, maximum, 2, width), maximum * maximum)
            self.assertEqual(execute(maximum, 0, 3, width), 0)

    def test_division_remainder_layout(self):
        result = execute(13, 4, 3, 8)
        self.assertEqual(result & 0xff, 3)
        self.assertEqual((result >> 8) & 0xff, 1)

    def test_shift_contract(self):
        self.assertEqual(execute(128, 1, 7, 8), 256)


if __name__ == '__main__':
    unittest.main()
