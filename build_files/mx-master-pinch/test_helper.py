# SPDX-License-Identifier: Apache-2.0
"""Regression tests for input forwarding and pinch lifetimes."""

from pathlib import Path
import runpy
import unittest
from types import SimpleNamespace

from evdev import InputEvent, ecodes as ev


HELPER = runpy.run_path(str(Path(__file__).resolve().parents[2] / "system_files/usr/bin/mx-master-pinch"))
MouseRelay = HELPER["MouseRelay"]
Pinch = HELPER["Pinch"]


class Output:
    def __init__(self):
        self.events = []

    def write(self, kind, code, value):
        self.events.append((kind, code, value))

    def write_event(self, event):
        self.write(event.type, event.code, event.value)

    def syn(self):
        self.write(ev.EV_SYN, ev.SYN_REPORT, 0)


class PinchSink:
    def __init__(self):
        self.scroll = []
        self.ends = 0

    def add_scroll(self, units, _now):
        if units:
            self.scroll.append(units)

    def end(self):
        self.ends += 1


class RelayTests(unittest.TestCase):
    def setUp(self):
        self.pointer = Output()
        self.pinch = PinchSink()
        self.mouse = SimpleNamespace(active_keys=lambda: [])
        self.relay = MouseRelay(self.mouse, self.pointer, self.pinch)

    def frame(self, *events):
        for kind, code, value in (*events, (ev.EV_SYN, ev.SYN_REPORT, 0)):
            self.relay.receive(InputEvent(0, 0, kind, code, value))

    def test_plain_movement_click_and_wheel_are_forwarded(self):
        events = (
            (ev.EV_REL, ev.REL_X, 2),
            (ev.EV_KEY, ev.BTN_LEFT, 1),
            (ev.EV_REL, ev.REL_WHEEL_HI_RES, 120),
            (ev.EV_REL, ev.REL_WHEEL, 1),
        )
        self.frame(*events)
        self.assertEqual(self.pointer.events[:-1], list(events))
        self.assertEqual(self.pinch.scroll, [])

    def test_back_consumes_only_vertical_scroll_and_deduplicates_reports(self):
        self.frame((ev.EV_KEY, ev.BTN_SIDE, 1))
        self.frame(
            (ev.EV_REL, ev.REL_WHEEL, 1),
            (ev.EV_REL, ev.REL_WHEEL_HI_RES, 120),
            (ev.EV_REL, ev.REL_HWHEEL, -1),
        )
        self.frame((ev.EV_REL, ev.REL_WHEEL, -1))
        self.frame((ev.EV_KEY, ev.BTN_SIDE, 0))
        self.frame((ev.EV_REL, ev.REL_WHEEL, 1))
        self.assertEqual(self.pinch.scroll, [120, -120])
        self.assertEqual(self.pinch.ends, 1)
        self.assertEqual(
            [event for event in self.pointer.events if event[0] != ev.EV_SYN],
            [(ev.EV_REL, ev.REL_HWHEEL, -1), (ev.EV_REL, ev.REL_WHEEL, 1)],
        )

    def test_dropped_frame_releases_virtual_key_and_resets_back(self):
        self.frame((ev.EV_KEY, ev.BTN_LEFT, 1), (ev.EV_KEY, ev.BTN_BACK, 1))
        self.relay.receive(InputEvent(0, 0, ev.EV_SYN, ev.SYN_DROPPED, 0))
        self.frame((ev.EV_REL, ev.REL_WHEEL, 1))
        self.frame((ev.EV_REL, ev.REL_WHEEL, 1))
        self.assertIn((ev.EV_KEY, ev.BTN_LEFT, 0), self.pointer.events)
        self.assertEqual(self.pinch.scroll, [])
        self.assertEqual(self.pinch.ends, 1)
        self.assertIn((ev.EV_REL, ev.REL_WHEEL, 1), self.pointer.events)


class PinchTests(unittest.TestCase):
    def advance(self, pinch, count):
        for _ in range(count):
            if pinch.deadline is None:
                break
            pinch.update(pinch.deadline)

    def test_scroll_directions_change_two_finger_spacing_and_lift(self):
        for direction in (-1, 1):
            with self.subTest(direction=direction):
                output = Output()
                pinch = Pinch(output)
                pinch.add_scroll(direction * 120, 0)
                self.advance(pinch, 1)
                initial_gap = pinch.half_gap
                self.advance(pinch, 4)
                self.assertGreater((pinch.half_gap - initial_gap) * direction, 0)
                pinch.end()
                self.assertEqual(output.events.count((ev.EV_ABS, ev.ABS_MT_TRACKING_ID, -1)), 2)
                self.assertIsNone(pinch.deadline)

    def test_delayed_scroll_wakes_pending_idle_deadline(self):
        pinch = Pinch(Output())
        pinch.add_scroll(120, 0)
        for _ in range(20):
            if pinch.deadline == pinch.idle_at:
                break
            pinch.update(pinch.deadline)
        self.assertEqual(pinch.deadline, pinch.idle_at)
        now = pinch.idle_at - 0.05
        pinch.add_scroll(-120, now)
        self.assertEqual(pinch.deadline, now)

    def test_large_delta_restarts_before_exceeding_touchpad_bounds(self):
        output = Output()
        pinch = Pinch(output)
        pinch.add_scroll(10000, 0)
        self.advance(pinch, 70)
        positions = [value for kind, code, value in output.events if (kind, code) == (ev.EV_ABS, ev.ABS_MT_POSITION_X)]
        self.assertTrue(positions)
        self.assertTrue(all(0 < value < HELPER["WIDTH"] for value in positions))
        self.assertIn((ev.EV_ABS, ev.ABS_MT_TRACKING_ID, -1), output.events)


if __name__ == "__main__":
    unittest.main()
