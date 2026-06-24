import cv2
from ultralytics import YOLO
import pyttsx3
import threading
import time

# ---------- CONFIGURATION ----------
USE_SPEECH = True           # Set to False if you don't want voice output
CONFIDENCE_THRESHOLD = 0.5  # Lower = more detections but more false positives
MODEL_NAME = "yolov8n.pt"   # Pre-trained COCO model (80 classes)
CAMERA_ID = 0               # 0 = built-in webcam; change to video file path if needed
# -----------------------------------

# Load the YOLO model (it will download automatically the first time)
model = YOLO(MODEL_NAME)

# Setup text-to-speech engine
if USE_SPEECH:
    engine = pyttsx3.init()
    engine.setProperty('rate', 150)
    last_spoken_time = 0
    SPOKEN_COOLDOWN = 2.0   # seconds between speech events

def speak(text):
    """Speak text in a background thread (does not block the camera)."""
    def _speak():
        engine.say(text)
        engine.runAndWait()
    threading.Thread(target=_speak, daemon=True).start()

def main():
    cap = cv2.VideoCapture(CAMERA_ID)
    if not cap.isOpened():
        print("Error: Could not open camera. Check if it is connected.")
        return

    print("Press 'q' to quit. Detecting all 80 COCO classes (person, chair, cell phone, ...)")

    while True:
        success, frame = cap.read()
        if not success:
            break

        # Run detection on the current frame
        results = model(frame, conf=CONFIDENCE_THRESHOLD)

        # Collect unique object names detected in this frame
        detected_classes = set()
        for r in results:
            if r.boxes is not None:
                for box in r.boxes:
                    cls_id = int(box.cls[0])
                    class_name = model.names[cls_id]
                    detected_classes.add(class_name)

        # Print to console (overwrites the same line)
        if detected_classes:
            print(f"\rDetected: {', '.join(detected_classes)}", end="")
        else:
            print("\rNo object detected           ", end="")

        # Voice output (if enabled)
        if USE_SPEECH and detected_classes:
            global last_spoken_time
            now = time.time()
            if now - last_spoken_time >= SPOKEN_COOLDOWN:
                speech_text = " and ".join(detected_classes)
                speak(f"I see {speech_text}")
                last_spoken_time = now

        # Show the frame with bounding boxes drawn by Ultralytics
        annotated_frame = results[0].plot()
        cv2.imshow("Detect Anything - YOLOv8", annotated_frame)

        # Press 'q' to exit
        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

    cap.release()
    cv2.destroyAllWindows()
    if USE_SPEECH:
        engine.stop()

if __name__ == "__main__":
    main()