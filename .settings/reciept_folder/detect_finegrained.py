import cv2
import torch
from ultralytics import YOLO
from PIL import Image
from transformers import CLIPProcessor, CLIPModel
import numpy as np

# ---------- CONFIGURATION ----------
CONFIDENCE_THRESHOLD = 0.5
MODEL_NAME = "yolov8n.pt"
CAMERA_ID = 0

# List of phone models to recognise (add or remove as you like)
PHONE_CANDIDATES = [
    "iPhone 15 Pro", "iPhone 14", "iPhone 13",
    "Samsung Galaxy S24", "Samsung Galaxy S23",
    "Google Pixel 8", "Google Pixel 7",
    "OnePlus 12", "Xiaomi 14", "Nothing Phone 2"
]

# List of chair styles to recognise
CHAIR_CANDIDATES = [
    "office chair", "dining chair", "armchair",
    "rocking chair", "folding chair", "bean bag",
    "throne", "wheelchair"
]

# -----------------------------------

# Load YOLO
yolo = YOLO(MODEL_NAME)

# Load CLIP model and processor
device = "cuda" if torch.cuda.is_available() else "cpu"
clip_model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32").to(device)
clip_processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

def classify_crop(image_crop, candidate_labels):
    """
    Use CLIP to classify a cropped image into one of the candidate labels.
    Returns the best matching label.
    """
    # Convert OpenCV BGR to RGB and then to PIL
    rgb_crop = cv2.cvtColor(image_crop, cv2.COLOR_BGR2RGB)
    pil_image = Image.fromarray(rgb_crop)

    inputs = clip_processor(text=candidate_labels, images=pil_image, return_tensors="pt", padding=True).to(device)
    with torch.no_grad():
        outputs = clip_model(**inputs)
        logits_per_image = outputs.logits_per_image  # image-text similarity scores
        probs = logits_per_image.softmax(dim=1)       # probabilities

    best_idx = probs.argmax().item()
    best_label = candidate_labels[best_idx]
    confidence = probs[0, best_idx].item()
    return best_label, confidence

def main():
    cap = cv2.VideoCapture(CAMERA_ID)
    if not cap.isOpened():
        print("Cannot open camera")
        return

    print("Press 'q' to quit. Detecting and fine-grained classifying phones and chairs...")

    while True:
        ret, frame = cap.read()
        if not ret:
            break

        # Run YOLO
        results = yolo(frame, conf=CONFIDENCE_THRESHOLD)

        # Draw standard YOLO boxes and labels
        annotated = results[0].plot()

        # For each detection, if it's a phone or chair, run CLIP on the crop
        boxes = results[0].boxes
        if boxes is not None:
            for box in boxes:
                cls_id = int(box.cls[0])
                class_name = yolo.names[cls_id]
                x1, y1, x2, y2 = map(int, box.xyxy[0].tolist())
                confidence = float(box.conf[0])

                # Crop the region from the original frame (not annotated)
                crop = frame[y1:y2, x1:x2]
                if crop.size == 0:
                    continue

                fine_label = None
                fine_conf = 0.0

                if class_name == "cell phone":
                    fine_label, fine_conf = classify_crop(crop, PHONE_CANDIDATES)
                    # Add fine-grained info to the annotated frame
                    label_text = f"{fine_label} ({fine_conf:.2f})"
                    cv2.rectangle(annotated, (x1, y1), (x2, y2), (0, 255, 0), 2)
                    cv2.putText(annotated, label_text, (x1, y1-10), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0,255,0), 2)
                    print(f"Phone detected: {fine_label} (confidence: {fine_conf:.2f})")

                elif class_name == "chair":
                    fine_label, fine_conf = classify_crop(crop, CHAIR_CANDIDATES)
                    label_text = f"{fine_label} ({fine_conf:.2f})"
                    cv2.rectangle(annotated, (x1, y1), (x2, y2), (0, 255, 255), 2)
                    cv2.putText(annotated, label_text, (x1, y1-10), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0,255,255), 2)
                    print(f"Chair detected: {fine_label} (confidence: {fine_conf:.2f})")
                else:
                    # For other objects, just keep YOLO's original label
                    # (already drawn by results[0].plot())
                    pass

        cv2.imshow("Fine-grained Object Detection", annotated)
        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

    cap.release()
    cv2.destroyAllWindows()

if __name__ == "__main__":
    main()