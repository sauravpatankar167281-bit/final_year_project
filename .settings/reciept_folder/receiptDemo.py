import argparse
import os
import time
from collections import Counter
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent
os.environ.setdefault("YOLO_CONFIG_DIR", str(PROJECT_DIR))

import cv2
from ultralytics import YOLO


WINDOW_NAME = "Advanced YOLO Object Detection"


def build_parser():
    parser = argparse.ArgumentParser(
        description="Real-time object detection using YOLO and your webcam."
    )
    parser.add_argument(
        "--model",
        default="yolov8n.pt",
        help="YOLO model path/name. Examples: yolov8n.pt, yolov8s.pt, yolov8m.pt",
    )
    parser.add_argument(
        "--source",
        default="0",
        help="Camera index or video/image path. Use 0 for default webcam.",
    )
    parser.add_argument(
        "--conf",
        type=float,
        default=0.45,
        help="Minimum confidence score for detection.",
    )
    parser.add_argument(
        "--iou",
        type=float,
        default=0.45,
        help="IoU threshold used by YOLO non-max suppression.",
    )
    parser.add_argument(
        "--imgsz",
        type=int,
        default=640,
        help="Image size used for YOLO inference.",
    )
    parser.add_argument(
        "--device",
        default=None,
        help="Device to run on: cpu, 0, 1, etc. Leave empty for auto.",
    )
    parser.add_argument(
        "--save-dir",
        default="captures",
        help="Folder for screenshots and recordings.",
    )
    parser.add_argument(
        "--hide-fps",
        action="store_true",
        help="Hide FPS/object summary overlay.",
    )
    return parser


def parse_source(source):
    if str(source).isdigit():
        return int(source)
    return source


def draw_status(frame, fps, labels, recording, show_fps=True):
    if not show_fps:
        return frame

    object_count = len(labels)
    summary = "No object detected"
    if labels:
        common_objects = Counter(labels).most_common(4)
        summary = ", ".join(f"{name}: {count}" for name, count in common_objects)

    lines = [
        f"FPS: {fps:.1f}",
        f"Objects: {object_count}",
        summary,
        "Keys: q quit | s screenshot | r record",
    ]

    if recording:
        lines.append("REC")

    x, y = 12, 28
    for line in lines:
        color = (0, 0, 255) if line == "REC" else (255, 255, 255)
        cv2.putText(
            frame,
            line,
            (x, y),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.65,
            (0, 0, 0),
            4,
            cv2.LINE_AA,
        )
        cv2.putText(
            frame,
            line,
            (x, y),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.65,
            color,
            2,
            cv2.LINE_AA,
        )
        y += 26

    return frame


def create_video_writer(save_dir, width, height, fps=20.0):
    save_dir.mkdir(parents=True, exist_ok=True)
    file_name = time.strftime("recording_%Y%m%d_%H%M%S.avi")
    video_path = save_dir / file_name
    fourcc = cv2.VideoWriter_fourcc(*"XVID")
    writer = cv2.VideoWriter(str(video_path), fourcc, fps, (width, height))
    return writer, video_path


def save_screenshot(frame, save_dir):
    save_dir.mkdir(parents=True, exist_ok=True)
    file_name = time.strftime("screenshot_%Y%m%d_%H%M%S.jpg")
    image_path = save_dir / file_name
    cv2.imwrite(str(image_path), frame)
    print(f"Screenshot saved: {image_path}")


def run_detection(args):
    save_dir = Path(args.save_dir)
    source = parse_source(args.source)

    print("Loading YOLO model...")
    model = YOLO(args.model)

    cap = cv2.VideoCapture(source)
    if not cap.isOpened():
        raise RuntimeError(
            f"Could not open source '{args.source}'. Check your webcam/video path."
        )

    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH)) or 1280
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT)) or 720

    recording = False
    writer = None
    previous_time = time.time()
    fps = 0.0

    print("Object detection started.")
    print("Press q to quit, s for screenshot, r to start/stop recording.")

    try:
        while True:
            ok, frame = cap.read()
            if not ok:
                print("No frame received. Stopping detection.")
                break

            current_time = time.time()
            elapsed = current_time - previous_time
            previous_time = current_time
            if elapsed > 0:
                fps = 1.0 / elapsed

            results = model.predict(
                frame,
                conf=args.conf,
                iou=args.iou,
                imgsz=args.imgsz,
                device=args.device,
                verbose=False,
            )

            result = results[0]
            annotated_frame = result.plot()

            labels = []
            if result.boxes is not None:
                for cls_id in result.boxes.cls:
                    labels.append(model.names[int(cls_id)])

            draw_status(
                annotated_frame,
                fps=fps,
                labels=labels,
                recording=recording,
                show_fps=not args.hide_fps,
            )

            if recording and writer is not None:
                writer.write(annotated_frame)

            cv2.imshow(WINDOW_NAME, annotated_frame)
            key = cv2.waitKey(1) & 0xFF

            if key == ord("q"):
                break
            if key == ord("s"):
                save_screenshot(annotated_frame, save_dir)
            if key == ord("r"):
                recording = not recording
                if recording:
                    writer, video_path = create_video_writer(save_dir, width, height)
                    print(f"Recording started: {video_path}")
                else:
                    if writer is not None:
                        writer.release()
                        writer = None
                    print("Recording stopped.")
    finally:
        cap.release()
        if writer is not None:
            writer.release()
        cv2.destroyAllWindows()


def main():
    parser = build_parser()
    args = parser.parse_args()
    run_detection(args)


if __name__ == "__main__":
    main()
