# Plant Disease Detector 🌱

A comprehensive Flutter mobile application that analyzes plant images to detect diseases and provide detailed information about plant health, care recommendations, and disease management strategies.

## Project Overview

Plant Disease Detector is an intelligent mobile application designed to help users identify and manage plant diseases using advanced machine learning. The app combines real-time image classification, comprehensive plant information, and user-friendly features to provide a complete plant health monitoring solution.

### Key Features
- **Real-time Disease Detection**: Capture plant images and receive instant analysis
- **Detailed Disease Information**: Access comprehensive information about identified diseases
- **Favorites Management**: Save your favorite plants and disease records for future reference
- **Disease History**: Track and review previously analyzed plants
- **Beautiful & Intuitive UI**: Clean, modern design for optimal user experience

---

## Minimum Technical Requirements Compliance

### ✅ 1. Use of APIs
**Status**: ✓ Implemented
- **Perenual Free Plant API**: Integrates with the Perenual API (https://perenual.com/docs/api) to fetch detailed plant information, disease data, and care recommendations
- **Data Display**: 
  - List view showing detected diseases with relevant information
  - Detail view providing comprehensive disease management strategies and plant care tips
  - Real-time API responses integrated seamlessly into the UI
  - Plant details and treatment recommendations from Perenual database

### ✅ 2. Database (Local or Remote)
**Status**: ✓ Implemented
- **Technology**: SQLite (Local Database)
- **Functionality**:
  - Favorites system to save and manage plant records
  - Disease history tracking for analyzed plants
  - Local caching of API responses for offline access
  - User notes and observations storage

### ✅ 3. State Management
**Status**: ✓ Implemented
- **Provider Pattern**: Uses Flutter's Provider package for efficient state management
- **Features**:
  - Plant provider for managing disease detection data
  - UI state management for loading, success, and error states
  - Reactive updates across the application
  - Clean separation of business logic from UI

### ✅ 4. Multimedia Resources
**Status**: ✓ Implemented
- **Images**: 
  - Plant image capture and display
  - Disease reference images from API
  - Processed image visualization with detection results
- **Additional Multimedia**:
  - **Charts**: FL Chart integration for plant health statistics and disease trend visualization
  - Plant analysis visualizations and progress tracking

### ✅ 5. Design and Creativity
**Status**: ✓ Implemented
- **Visual Design**:
  - Modern, attractive Material Design interface
  - Intuitive navigation between screens
  - Color-coded disease severity indicators
  - Smooth transitions and animations
- **User Experience**:
  - Intuitive image capture interface
  - Clear disease classification displays
  - Easy-to-navigate history and favorites sections
  - Responsive design for various screen sizes

### ✅ 6. AI / Machine Learning
**Status**: ✓ Implemented
- **Technology**: TensorFlow Lite (TFLite)
- **Model**: 
  - Pre-trained plant disease classification model (best.pt converted to TFLite format)
  - Lightweight model optimized for mobile devices
  - Real-time inference on device
- **Functionality**:
  - Image classification for disease detection
  - Confidence scoring for prediction accuracy
  - Multi-class disease classification
  - Seamless integration with Flutter UI

---

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/
│   └── plant_favorite.dart   # Data models for favorites
├── providers/
│   └── plant_provider.dart   # State management with Provider
├── services/
│   ├── classifier_service.dart   # ML model integration (TFLite)
│   └── database_service.dart     # SQLite database operations
└── views/
    ├── home_view.dart        # Main camera and detection screen
    └── history_view.dart     # Disease history and favorites
```

---

## Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Android SDK / Xcode (for respective platforms)
- Camera permission enabled on device

### Installation

1. Clone the repository
2. Navigate to the project directory
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

---

## Dependencies

Key packages used in this project:
- **provider**: State management
- **camera**: Image capture
- **image_picker**: Gallery image selection
- **sqflite**: Local database
- **tflite_flutter**: ML model integration
- **fl_chart**: Data visualization
- **url_launcher**: External link handling

For complete dependency list, see `pubspec.yaml`

---

## Technical Highlights

- **On-Device ML**: Uses TensorFlow Lite for fast, privacy-preserving disease detection
- **Local Storage**: SQLite for secure, offline-capable data persistence
- **Reactive Architecture**: Provider pattern ensures responsive UI updates
- **Cross-Platform**: Developed with Flutter for both iOS and Android
- **Optimized Performance**: Efficient image processing and model inference

---

## License

This project is part of the Advanced Mobile Applications course (6th semester).

## Contributors

Developed as a comprehensive Flutter application demonstrating modern mobile development practices and AI integration.
