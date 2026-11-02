"""Camera-free filter regressions; no third-party dependencies."""
import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'bridge'))
from pose_bridge import IntentFilter, arguments


class PoseBridgeTest(unittest.TestCase):
    def setUp(self):
        self.c = arguments([])
        self.filter = IntentFilter(self.c)
        self.now = 0.0

    def feed(self, center, seconds=.8, quality=1):
        result = None
        for _ in range(round(seconds / .05)):
            self.now += .05
            result = self.filter.update(center, quality, self.now)
        return result

    def test_uncalibrated_and_unstable_neutral(self):
        self.assertEqual(self.feed(.5, .3), (0, False))
        for x in [.4, .6] * 10:
            self.assertEqual(self.feed(x, .05), (0, False))
        self.assertEqual(self.feed(.5), (0, True))

    def test_directions_mirror_neutral_and_deadzone(self):
        self.feed(.5)
        self.assertEqual(self.feed(.68), (-1, True))
        self.assertEqual(self.feed(.5), (0, True))
        self.assertEqual(self.feed(.32), (1, True))
        self.assertEqual(self.feed(.5), (0, True))
        self.assertEqual(self.feed(.56), (0, True))
        self.c.mirror = False
        self.filter = IntentFilter(self.c)
        self.feed(.5)
        self.assertEqual(self.feed(.68), (1, True))

    def test_short_spike_and_hysteresis(self):
        self.c.smoothing = .001
        self.feed(.5)
        self.assertEqual(self.feed(.68, .1), (0, True))
        self.assertEqual(self.feed(.5, .2), (0, True))
        self.assertEqual(self.feed(.68), (-1, True))
        self.assertEqual(self.feed(.565), (-1, True))
        self.assertEqual(self.feed(.54), (0, True))

    def test_loss_reacquisition_gap_and_recalibration(self):
        self.feed(.5)
        self.feed(.68)
        self.assertEqual(self.feed(None, .05, 0), (0, False))
        self.assertEqual(self.feed(.68, .05), (0, True))
        self.feed(.68)
        self.assertEqual(self.feed(.68, .05, .2), (0, False))
        self.assertEqual(self.feed(float('nan'), .05), (0, False))
        self.assertEqual(self.feed(1.2, .05), (0, False))
        self.feed(.68)
        self.now += 1
        self.assertEqual(self.feed(.68, .05), (0, True))
        self.filter = IntentFilter(self.c)
        self.assertEqual(self.feed(.68, .2), (0, False))
        self.assertEqual(self.feed(.68), (0, True))


if __name__ == '__main__':
    unittest.main()
