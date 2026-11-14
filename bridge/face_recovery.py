"""One current-frame crop retry using an independent IMAGE Face Landmarker."""
import math
from types import SimpleNamespace


class FaceRecovery:
    def __init__(self, cv, mp, vision, config):
        self.cv, self.mp, self.c = cv, mp, config
        options = vision.FaceLandmarkerOptions(
            base_options=mp.tasks.BaseOptions(model_asset_path=str(config.face_model)),
            running_mode=vision.RunningMode.IMAGE, num_faces=1,
            min_face_detection_confidence=config.detection_quality,
            min_face_presence_confidence=config.presence_quality,
            output_facial_transformation_matrixes=True)
        self.landmarker = vision.FaceLandmarker.create_from_options(options)
        self.box, self.last_seen = None, None
        self.last_attempted = False

    def remember(self, points, captured):
        if not points or not all(math.isfinite(p.x) and math.isfinite(p.y) for p in points):
            return
        self.box = (min(p.x for p in points), min(p.y for p in points),
                    max(p.x for p in points), max(p.y for p in points))
        self.last_seen = captured

    def bounds(self, shape, captured):
        if self.box is None or self.last_seen is None or not 0 <= captured-self.last_seen <= self.c.face_retry_seconds:
            return None
        h, w = shape[:2]
        x0, y0, x1, y1 = self.box
        # A square crop preserves pixel aspect; padding accommodates nodding.
        size = max((x1-x0)*w, (y1-y0)*h)*(1+2*self.c.face_retry_padding)
        if size < 32:
            return None
        cx, cy = (x0+x1)*w/2, (y0+y1)*h/2
        box = (max(0, math.floor(cx-size/2)), max(0, math.floor(cy-size/2)),
               min(w, math.ceil(cx+size/2)), min(h, math.ceil(cy+size/2)))
        x0, y0, x1, y1 = box
        if min(x1-x0,y1-y0) < 32 or (x1-x0)*(y1-y0) >= w*h*.85:
            return None # Avoid repeating effectively the same full-frame scan.
        return box

    def detect(self, image, captured, now):
        self.last_attempted = False
        box = self.bounds(image.shape, captured)
        if box is None or not 0 <= now-captured < self.c.max_age:
            return None
        x0, y0, x1, y1 = box
        crop = image[y0:y1, x0:x1]
        scale = min(2., max(1., self.c.face_retry_size/max(crop.shape[:2])))
        if scale > 1:
            crop = self.cv.resize(crop, None, fx=scale, fy=scale)
        self.last_attempted = True
        result = self.landmarker.detect(self.mp.Image(image_format=self.mp.ImageFormat.SRGB,
            data=self.cv.cvtColor(crop, self.cv.COLOR_BGR2RGB)))
        if not result.face_landmarks or not result.facial_transformation_matrixes:
            return None
        h, w = image.shape[:2]
        # Reproject points for the existing original-frame geometry gate/preview.
        # Matrices remain the newly inferred crop pose; existing angle/jump guards apply.
        points = [SimpleNamespace(x=(x0+p.x*(x1-x0))/w, y=(y0+p.y*(y1-y0))/h)
                  for p in result.face_landmarks[0]]
        return SimpleNamespace(face_landmarks=[points],
            facial_transformation_matrixes=result.facial_transformation_matrixes)

    def close(self):
        self.landmarker.close()
