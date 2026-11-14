"""Current-frame geometry gates; no image capture or stale pose extrapolation."""
import math


def face_visible(points, margin=.12, minimum_fraction=.7):
    if not points or not all(math.isfinite(p.x) and math.isfinite(p.y) and
                             -margin <= p.x <= 1+margin and -margin <= p.y <= 1+margin for p in points):
        return False
    fraction = sum(0 <= p.x <= 1 and 0 <= p.y <= 1 for p in points)/len(points)
    cx, cy = sum(p.x for p in points)/len(points), sum(p.y for p in points)/len(points)
    return fraction >= minimum_fraction and 0 < cx < 1 and 0 < cy < 1


def shoulder_observation(points, calibrated_width, margin=.12, minimum_anchor=.6, inset=.02, minimum_pair=.4):
    """Return center/width/quality, preview points, and inferred shoulder index.

    Calibration requires two real in-frame shoulders. Afterwards one fresh,
    confident shoulder may anchor a fixed-width estimate at the frame border.
    No fallback for an occluded in-frame shoulder or for two absent shoulders.
    """
    if len(points) != 2 or not all(math.isfinite(p.x) and math.isfinite(p.y) for p in points):
        return None, None, -1
    confidence = [min(p.visibility or 0., p.presence or 0.) for p in points]
    inside = [0 <= p.x <= 1 and 0 <= p.y <= 1 for p in points]
    coords = [(p.x, p.y) for p in points]
    if all(inside) and all(math.isfinite(q) for q in confidence) and (min(confidence) >= minimum_pair or calibrated_width is None):
        return ((points[0].x+points[1].x)/2, abs(points[0].x-points[1].x), min(confidence)), coords, -1
    anchors = [inset <= p.x <= 1-inset and inset <= p.y <= 1-inset for p in points]
    if (calibrated_width is None or not .06 < calibrated_width < .8 or sum(anchors) != 1 or
            not all(-margin <= p.x <= 1+margin and -margin <= p.y <= 1+margin for p in points)):
        return None, None, -1
    anchor = anchors.index(True)
    if not math.isfinite(confidence[anchor]) or confidence[anchor] < minimum_anchor:
        return None, None, -1
    span = points[0].x-points[1].x
    if not .65*calibrated_width <= abs(span) <= 1.35*calibrated_width:
        return None, None, -1
    missing = 1-anchor
    offset = math.copysign(calibrated_width, span)*(1 if missing == 0 else -1)
    estimated = points[anchor].x+offset
    # The model's border projection must agree with the calibrated geometry.
    if abs(estimated-points[missing].x) > calibrated_width*.2:
        return None, None, -1
    coords[missing] = (estimated, points[missing].y)
    center = (points[anchor].x+estimated)/2
    return (center, calibrated_width, min(confidence[anchor], minimum_anchor)), coords, missing
