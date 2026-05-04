"""
Download best.pt from Hugging Face and convert to TFLite
"""
from ultralytics import YOLO
import os
import urllib.request

# Create assets folder if needed
os.makedirs('assets', exist_ok=True)

print("Downloading model from Hugging Face...")
model_url = "https://huggingface.co/foduucom/plant-leaf-detection-and-classification/resolve/main/best.pt"
model_path = "best.pt"

try:
    urllib.request.urlretrieve(model_url, model_path)
    print(f"✓ Downloaded best.pt successfully ({os.path.getsize(model_path) / (1024*1024):.1f} MB)")
except Exception as e:
    print(f"Error downloading model: {e}")
    exit(1)

print("Loading model...")
try:
    model = YOLO(model_path)
    print("✓ Model loaded successfully")
except Exception as e:
    print(f"Error loading model: {e}")
    exit(1)

print("\nConverting to TFLite format (this may take a few minutes)...")
try:
    # Export to TFLite - use integer quantization for smaller size
    export_path = model.export(format='tflite', imgsz=416)
    print(f"✓ Conversion complete!")
    print(f"Model saved to: {export_path}")
    
    # Move to assets
    import shutil
    dest = 'assets/plant_disease_model.tflite'
    if os.path.exists(export_path):
        shutil.move(export_path, dest)
        size_mb = os.path.getsize(dest) / (1024 * 1024)
        print(f"✓ Moved to assets folder: {dest} ({size_mb:.1f} MB)")
    
except Exception as e:
    print(f"✗ Conversion failed: {e}")
    import traceback
    traceback.print_exc()
