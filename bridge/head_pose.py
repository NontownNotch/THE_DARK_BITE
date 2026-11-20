"""Head pose intent filtering; no camera, hips, or hardware dependencies."""
from collections import deque
import math
import statistics


def head_angles(matrix, *, include_yaw=False):
    """Canonical->camera Rz*Ry*Rx rotation; positive pitch points down."""
    if len(matrix) != 4 or any(len(row) != 4 for row in matrix):
        raise ValueError('Expected 4x4 face transform')
    if not all(math.isfinite(float(v)) for row in matrix for v in row):
        raise ValueError('Non-finite face transform')
    lengths = [math.sqrt(sum(float(matrix[r][c])**2 for r in range(3))) for c in range(3)]
    if min(lengths) < 1e-6:
        raise ValueError('Degenerate rotation')
    r = [[float(matrix[i][c])/lengths[c] for c in range(3)] for i in range(3)]
    if abs(r[2][0]) > math.sin(math.radians(50)):
        raise ValueError('Face yaw exceeds 50 degrees')
    pitch_roll = (math.degrees(math.atan2(r[2][1], r[2][2])),
                  math.degrees(math.atan2(r[1][0], r[0][0])))
    return (*pitch_roll, math.degrees(math.asin(-r[2][0]))) if include_yaw else pitch_roll


class IntentFilter:
    def __init__(self, config):
        self.c = config
        self.neutral = None
        self.shoulders = ShoulderFilter(config)
        self.head_valid = False
        self.quality = 0.0
        self.samples = deque(maxlen=180)
        self.smooth = self.forward = self.pitch = self.roll = 0.0
        self.side = self.rejected_jumps = 0
        self.valid = self.paused = False
        self.last_capture = self.last_valid = self.last_angles = None
        self.reverse_since = None

    def _invalid(self, now, stale=False):
        self.valid = False
        self.side, self.smooth, self.forward = 0, 0.0, 0.0
        self.reverse_since = self.last_angles = None
        self.paused = self.neutral is not None
        return 0, False

    @staticmethod
    def axis(value, dead, full):
        return math.copysign(min(1., max(0., (abs(value)-dead)/(full-dead))), value)

    @property
    def calibrated(self):
        return self.neutral is not None or self.shoulders.neutral is not None

    def update(self, angles, quality, now, width=None, captured=None, auto_neutral=False):
        # Independent channels share frame freshness, never each other's direction.
        self.valid = self.head_valid
        _, self.head_valid = self._update_head(angles, quality, now, captured)
        center, span, shoulder_quality = width if width is not None else (None, 0., 0.)
        self.shoulders.update(center, shoulder_quality, now, span, captured, auto_neutral)
        self.smooth, self.side = self.shoulders.smooth, self.shoulders.side
        self.valid = self.head_valid or self.shoulders.valid
        self.paused = not self.valid and self.calibrated
        self.quality = max(quality if self.head_valid else 0., shoulder_quality if self.shoulders.valid else 0.)
        return self.side, self.valid

    def _update_head(self, angles, quality, now, captured=None):
        captured = now if captured is None else captured
        if not math.isfinite(captured) or not 0 <= now-captured <= self.c.max_age:
            return self._invalid(now, True)
        if self.last_capture is not None and captured <= self.last_capture:
            return self.side, self.valid
        if self.last_valid is not None and captured-self.last_valid > self.c.lost_seconds:
            self._invalid(now)
        self.last_capture = captured
        threshold = self.c.quality if self.neutral is None else (self.c.reacquire_quality if self.paused else self.c.tracking_quality)
        if (angles is None or len(angles) != 2 or not all(math.isfinite(v) and abs(v) <= self.c.head_angle_limit for v in angles)
                or not math.isfinite(quality) or not threshold <= quality <= 1):
            return self._invalid(now)
        if self.neutral is None:
            if self.samples and captured-self.samples[-1][0] > .35:
                self.samples.clear()
            self.samples.append((captured, *angles))
            if len(self.samples) < self.c.calibration_samples or captured-self.samples[0][0] < self.c.calibration_seconds:
                return 0, False
            if any(statistics.pstdev([s[i] for s in self.samples]) > 2 for i in (1, 2)):
                self.samples.clear()
                return 0, False
            self.neutral = tuple(statistics.median(s[i] for s in self.samples) for i in (1, 2))
            self.samples.clear()
        if self.last_angles is not None and max(abs(a-b) for a,b in zip(angles,self.last_angles)) > 30:
            self.rejected_jumps += 1
            return self._invalid(now)
        self.pitch, self.roll = (angles[i]-self.neutral[i] for i in (0,1))
        target = self.axis(self.pitch*self.c.pitch_sign, self.c.pitch_deadzone, self.c.pitch_range)
        dt = min(.1, max(0., captured-self.last_valid)) if self.last_valid is not None else .05
        if target < 0:
            if self.forward > 0:
                target, self.reverse_since = 0., None
            else:
                self.reverse_since = captured if self.reverse_since is None else self.reverse_since
                target *= self.c.reverse_ratio if captured-self.reverse_since >= self.c.reverse_delay else 0.
        else:
            self.reverse_since = None
        if self.forward*target < 0:
            target = 0.
        rate = self.c.braking if target <= 0 or target < self.forward else self.c.acceleration
        self.forward += max(-rate*dt, min(rate*dt, target-self.forward))
        if abs(self.smooth) < .01:
            self.smooth = 0.
        self.side = int(math.copysign(1,self.smooth)) if self.smooth else 0
        self.last_valid, self.last_angles = captured, angles
        self.valid, self.paused = True, False
        return self.side, True


class ShoulderFilter:
    """Fixed neutral shoulder width; continuous turn, never integrate position."""
    def __init__(self, config):
        self.c = config
        self.neutral = self.width = None
        self.samples = deque(maxlen=180)
        self.smooth = 0.0
        self.side = 0
        self.valid = self.paused = False
        self.last_capture = self.last_valid = self.last_center = None
        self.jump = None
        self.rejected_jumps = 0
        self.limits = (0.0, 0.0)
        self.neutral_state = 'ACTIVE_TURN'
        self.neutral_window = deque(maxlen=180)
        self.initial_neutral = None
        self.neutral_reason = 'INITIALIZING'
        self.quality = 0.0

    @property
    def neutral_progress(self):
        if self.neutral is None:
            elapsed = self.samples[-1][0]-self.samples[0][0] if self.samples else 0.
            return min(1., elapsed/self.c.shoulder_calibration_seconds, len(self.samples)/self.c.calibration_samples)
        if not self.neutral_window:
            return 0.
        return min(1., (self.neutral_window[-1][0]-self.neutral_window[0][0])/self.c.neutral_stable_seconds)

    def _freeze_neutral(self, reason='FROZEN'):
        self.neutral_state = 'ACTIVE_TURN'
        self.neutral_window.clear()
        self.neutral_reason = reason

    def _refresh_limits(self):
        low = min(self.c.range_units, .75 * max(1e-6, (self.neutral-self.width/2-.005)/self.width))
        high = min(self.c.range_units, .75 * max(1e-6, (.995-self.neutral-self.width/2)/self.width))
        self.limits = (high, low) if self.c.mirror else (low, high)

    def _adapt_neutral(self, center, width, quality, captured, enabled):
        units = (center-self.neutral)/self.width * (-1 if self.c.mirror else 1)
        limit = self.limits[1] if units > 0 else self.limits[0]
        leave = min(self.c.neutral_exit, self.deadzone_for(limit))
        enter = leave*self.c.neutral_enter/self.c.neutral_exit
        if (not enabled or quality < self.c.neutral_quality or
                abs(width/self.width-1) > self.c.neutral_width_tolerance or
                abs(units) > leave or (self.neutral_state == 'ACTIVE_TURN' and abs(units) > enter)):
            reason = ('CONTEXT LOCK' if not enabled else 'LOW QUALITY' if quality < self.c.neutral_quality else
                      'WIDTH CHANGED' if abs(width/self.width-1) > self.c.neutral_width_tolerance else
                      'TURN / OUTSIDE NEUTRAL')
            self._freeze_neutral(reason)
            return
        if self.neutral_state == 'ACTIVE_TURN':
            self.neutral_state = 'NEUTRAL_CANDIDATE'
        self.neutral_reason = 'HOLD STILL'
        self.neutral_window.append((captured, center))
        while len(self.neutral_window) > 2 and captured-self.neutral_window[1][0] >= self.c.neutral_stable_seconds:
            self.neutral_window.popleft()
        centers = [s[1] for s in self.neutral_window]
        middle = statistics.median(centers)
        noise = statistics.median(abs(value-middle) for value in centers)/self.width
        # Alternating detector noise is not motion. A sustained shift between
        # the beginning/end of the window still prevents adapting while moving.
        chunk = max(1, len(centers)//3)
        radius = self.c.neutral_jitter*self.width
        clipped = [max(middle-radius, min(middle+radius, value)) for value in centers]
        trend = (abs(statistics.mean(clipped[-chunk:])-statistics.mean(clipped[:chunk]))/self.width
                 if len(centers) >= 6 else 0.)
        if noise > self.c.neutral_jitter or trend > self.c.neutral_jitter:
            self.neutral_state = 'NEUTRAL_CANDIDATE'
            self.neutral_window.clear()
            self.neutral_window.append((captured, center))
            self.neutral_reason = 'JITTER / TIMER RESTART' if noise > self.c.neutral_jitter else 'MOTION / TIMER RESTART'
            return
        if captured-self.neutral_window[0][0] < self.c.neutral_stable_seconds:
            return
        self.neutral_state = 'NEUTRAL_STABLE'
        dt = min(.1, max(0., captured-self.last_valid)) if self.last_valid is not None else 0.
        step = self.c.neutral_drift_speed*self.width*dt
        shift = max(-step, min(step, middle-self.neutral))
        self.neutral += shift
        self.neutral_reason = 'ADJUSTING' if abs(shift) > 1e-10 else ('DRIFT SPEED ZERO' if step == 0 else 'CENTERED')
        self._refresh_limits()

    def _invalid(self, now, stale=False):
        self._freeze_neutral('FRAME STALE' if stale else 'TRACKING LOST')
        self.quality = 0.0
        self.valid = False
        self.side, self.smooth = 0, 0.0
        if self.neutral is not None and (stale or self.last_valid is None or now - self.last_valid > self.c.lost_seconds):
            self.paused = True
        return 0, False

    def deadzone_for(self, limit):
        # Preserve travel near frame edges while allowing a useful central band.
        return min(self.c.deadzone, limit * .6)

    def update(self, center, quality, now, width=.4, captured=None, auto_neutral=False):
        captured = now if captured is None else captured
        if not auto_neutral:
            self._freeze_neutral('CONTEXT LOCK') # RETURN/expired context also breaks a duplicate-frame stable window.
        if not math.isfinite(captured) or not 0 <= now - captured <= self.c.max_age:
            return self._invalid(now, stale=True)
        if self.last_capture is not None and captured <= self.last_capture:
            return self.side, self.valid
        if self.last_capture is not None and captured-self.last_capture > .35:
            self._freeze_neutral()
        self.last_capture = captured
        if self.neutral is not None and self.last_valid is not None and now - self.last_valid > self.c.lost_seconds:
            self.paused = True
        threshold = self.c.quality if self.neutral is None else (
            self.c.tracking_quality if not self.paused and self.last_valid is not None and now - self.last_valid <= self.c.lost_seconds else self.c.reacquire_quality)
        usable = (center is not None and math.isfinite(center) and .005 < center < .995
                  and math.isfinite(width) and .06 < width < .8
                  and math.isfinite(quality) and threshold <= quality <= 1)
        if not usable:
            return self._invalid(now)
        self.quality = quality
        self.paused = False  # A fresh, reacquired observation releases loss pause.
        if self.neutral is None:
            self.neutral_reason = 'INITIAL CALIBRATION'
            if self.samples and captured - self.samples[-1][0] > .35:
                self.samples.clear()
            self.samples.append((captured, center, width))
            if len(self.samples) < self.c.calibration_samples or captured - self.samples[0][0] < self.c.shoulder_calibration_seconds:
                return 0, False
            centers, widths = [s[1] for s in self.samples], [s[2] for s in self.samples]
            w0 = statistics.median(widths)
            if statistics.pstdev(centers) / w0 > .08 or statistics.pstdev(widths) / w0 > .12:
                self.samples.clear()
                self.samples.append((captured, center, width))
                self.neutral_reason = 'INITIAL: HOLD STILL'
                return 0, False
            self.neutral, self.width = statistics.median(centers), w0
            self.initial_neutral = self.neutral
            self._refresh_limits()
            self.samples.clear()
        if self.last_center is not None and abs(center - self.last_center) > max(.10, self.width * .65):
            if not (self.jump and 0 < captured - self.jump[0] < .3 and abs(center - self.jump[1]) < self.width * .18):
                self.jump = (captured, center)
                self.rejected_jumps += 1
                return self._invalid(now)
        self.jump = None
        self._adapt_neutral(center, width, quality, captured, auto_neutral)
        units = (center - self.neutral) / self.width * (-1 if self.c.mirror else 1)
        limit = self.limits[1] if units > 0 else self.limits[0]
        dead = self.deadzone_for(limit)
        target = 0.0 if abs(units) <= dead else math.copysign(min(1.0, (abs(units) - dead) / max(1e-7, limit - dead)), units)
        if target == 0.0:
            self.smooth = 0.0  # No residual input from pre-deadzone smoothing; mother retains braking inertia.
        dt = .1 if self.last_valid is None else min(.1, max(0.0, captured - self.last_valid))
        self.smooth += (target - self.smooth) * (1 - math.exp(-dt / self.c.smoothing))
        if abs(self.smooth) < .01:
            self.smooth = 0.0
        self.side = (1 if self.smooth > 0 else -1) if self.smooth else 0
        self.last_valid, self.last_center, self.valid = captured, center, True
        return self.side, True

