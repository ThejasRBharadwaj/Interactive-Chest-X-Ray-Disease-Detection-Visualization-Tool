# Interactive Chest X-Ray Classification and Visualization Tool

An AI-powered healthcare assistance application that analyzes chest X-ray images, predicts possible respiratory diseases, and provides visual explanations using Grad-CAM (Gradient-weighted Class Activation Mapping).

The project combines a deep learning model, a Flask REST API, an Android application, and Supabase to provide an interactive platform for uploading, analyzing, and managing chest X-ray records.

## Project Overview

The **Interactive Chest X-Ray Classification and Visualization Tool** aims to assist users in understanding chest X-ray images through automated image classification and explainable AI.

The system focuses on identifying four categories:

- Normal
- Pneumonia
- Tuberculosis
- COVID-19

The application provides model-generated prediction scores and Grad-CAM visualizations to highlight image regions that influence the model's predictions.

> **Disclaimer:** This project is developed for academic and research purposes. Its predictions and visualizations are experimental and are not clinically validated. It must not be used as a substitute for professional medical diagnosis.

## Key Features

- **User Authentication:** User registration and login with Supabase authentication.
- **X-Ray Upload:** Upload chest X-ray images through the Android application.
- **AI-Based Classification:** Analyze chest X-ray images using a trained deep learning model.
- **Grad-CAM Visualization:** Generate heatmap overlays to visualize image regions influencing model predictions.
- **Prediction Scores:** Display model-generated scores for supported disease categories.
- **Patient History:** Maintain uploaded X-ray records and analysis history.
- **Cloud Storage:** Store original X-ray images and related files using Supabase Storage.
- **REST API Integration:** Connect the Android application with the Flask backend.
- **Progression Tracking:** Provide historical analysis comparisons, with changes treated as experimental model outputs rather than confirmed clinical progression.

## Technology Stack

| Component | Technologies |
|---|---|
| Android Application | Kotlin, Jetpack Compose, Android Studio |
| Backend | Python, Flask |
| Deep Learning | TensorFlow, Keras |
| Model Architecture | CNN / DenseNet-based architecture |
| Explainable AI | Grad-CAM |
| Image Processing | Pillow, NumPy, Matplotlib |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| Cloud Storage | Supabase Storage |
| API Communication | REST API, JSON |

## System Architecture

The application follows a client-server architecture.

```text
             ANDROID APPLICATION
             (Kotlin / Jetpack Compose)
                       |
                       |
                  REST API
                       |
                       v
               FLASK BACKEND
                       |
          +------------+------------+
          |            |            |
          v            v            v
      Authentication  Image       Analysis
       Management    Upload      Processing
          |            |            |
          |            v            v
          |       Supabase       AI MODEL
          |       Storage        (TensorFlow)
          |                         |
          |                         v
          |                    Prediction
          |                         |
          |                         v
          |                    Grad-CAM
          |                    Generation
          |                         |
          +------------+------------+
                       |
                       v
                SUPABASE DATABASE
                (PostgreSQL)
```

## Project Structure

The following is the logical project structure. Adjust folder names if your repository uses a different layout.

```text
Interactive-Chest-XRay-Tool/
│
├── android-app/
│   └── app/
│       └── src/
│           └── main/
│               ├── java/
│               └── res/
│
├── backend/
│   │
│   ├── app/
│   │   ├── __init__.py
│   │   ├── config.py
│   │   ├── routes.py
│   │   ├── auth.py
│   │   ├── uploads.py
│   │   ├── progression.py
│   │   │
│   │   ├── ai/
│   │   │   └── provider.py
│   │   │
│   │   └── model/
│   │       ├── best_model.keras
│   │       ├── class_names.json
│   │       └── gradcam_utils.py
│   │
│   ├── requirements.txt
│   ├── .env.example
│   └── run.py
│
├── database/
│   ├── 001_initial_schema.sql
│   └── 002_rls_and_storage.sql
│
├── README.md
└── .gitignore
```

## Deep Learning Model

The project uses a trained deep learning model for chest X-ray image classification.

### Model Details

- Model format: Keras (`.keras`)
- Input image dimensions: 224 × 224
- Input channels: 3 (RGB)
- Output categories: Normal, Pneumonia, Tuberculosis, and COVID-19
- Framework: TensorFlow and Keras

### Grad-CAM Visualization

Grad-CAM is used to generate visual explanations for the model's predictions.

The process involves:

1. Passing the preprocessed X-ray image through the trained model.
2. Extracting feature maps from a convolutional layer.
3. Computing gradients of the selected prediction with respect to the feature maps.
4. Calculating importance weights using global average pooling of gradients.
5. Generating a heatmap from the weighted feature maps.
6. Overlaying the heatmap on the original X-ray image.

This visualization helps users understand which image regions influenced the model's output. It does not establish the presence or precise location of a disease.

## Application Workflow

1. The user registers or logs in through the Android application.
2. The user uploads a chest X-ray image.
3. The image is sent to the Flask backend through a REST API.
4. The backend validates the uploaded file.
5. The original image is stored in Supabase Storage.
6. The backend processes the image and passes it to the configured AI model provider.
7. The model generates classification scores.
8. Grad-CAM generates a visual explanation when supported by the configured model provider.
9. Analysis results and associated metadata are stored in Supabase PostgreSQL.
10. The Android application retrieves and displays the analysis results.

## Installation and Setup

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
cd Interactive-Chest-XRay-Tool
```

### 2. Backend Setup

Navigate to the backend directory:

```bash
cd backend
```

Create a Python virtual environment:

```bash
python -m venv .venv
```

Activate the environment on Windows:

```bash
.venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Ensure that all dependencies required by the TensorFlow model and Grad-CAM implementation are installed.

### 3. Environment Configuration

Create a `.env` file inside the backend directory.

Example configuration:

```env
FLASK_SECRET_KEY=your_secret_key
FLASK_DEBUG=1
PORT=5000

SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

AI_PROVIDER=mock
ALLOW_MOCK_IN_PRODUCTION=0
```

Replace the placeholder values with your own configuration.

**Security Notice:**
- Never upload your actual `.env` file to GitHub.
- Never expose the Supabase service-role key in the Android application or public repository.
- Use environment variables to manage sensitive credentials.

### 4. Supabase Setup

1. Create a project in Supabase.
2. Configure Supabase Authentication.
3. Enable email authentication and verification.
4. Execute the database SQL scripts in the Supabase SQL Editor.
5. Create the required private storage buckets:
   - `xray-originals`
   - `xray-derived`
   - `xray-reports`
6. Configure the Supabase credentials in the backend `.env` file.

### 5. Run the Flask Backend

From the backend directory:

```bash
python run.py
```

The backend should be accessible at:

```text
http://127.0.0.1:5000
```

Health check:

```text
GET /health
```

For Android emulator testing, use `10.0.2.2` instead of `127.0.0.1` when connecting to the host machine.

### 6. Run the Android Application

1. Open Android Studio.
2. Select **Open Project**.
3. Navigate to the Android application directory.
4. Allow Gradle synchronization to complete.
5. Configure the backend API base URL.
6. Run the application using an emulator or Android device.

## API Endpoints

The Flask backend exposes REST API endpoints for authentication, image uploads, analysis, and patient records.

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Backend health check |
| POST | `/api/auth/register` | Register a user |
| POST | `/api/auth/login` | Authenticate a user |
| POST | `/api/auth/logout` | Log out |
| GET | `/api/auth/me` | Retrieve current user |
| POST | `/api/xrays` | Upload an X-ray image |
| GET | `/api/xrays` | Retrieve X-ray records |
| POST | `/api/xrays/{xray_id}/analyze` | Analyze an uploaded X-ray |
| GET | `/api/analyses/{analysis_id}` | Retrieve analysis results |
| GET | `/api/analyses/{analysis_id}/report` | Retrieve analysis report |
| GET | `/api/analyses/{analysis_id}/gradcam` | Retrieve Grad-CAM visualization |
| GET | `/api/patients/me/history` | Retrieve patient history |
| GET | `/api/patients/me/progression` | Retrieve historical analysis comparisons |
| GET | `/api/admin/model-status` | Retrieve AI provider status |

Authenticated endpoints require the appropriate authentication credentials.

## Performance and Optimization

The implementation incorporates several practical considerations:

- Image resizing to a fixed input dimension of 224 × 224.
- Image validation before processing.
- Upload size restrictions to prevent excessively large files.
- Limited PDF page processing.
- Backend request timeouts for external service calls.
- Private cloud storage for uploaded medical images.
- Separation of AI model logic from API routes through a provider interface.

Additional optimizations, such as model caching, asynchronous inference, and database indexing, can be incorporated in future development.

## Testing

The project can be evaluated using the following test categories:

| Test Category | Test Description |
|---|---|
| Authentication Testing | Registration, login, and authentication validation |
| Upload Testing | Valid and invalid image uploads |
| Model Testing | Prediction generation using chest X-ray images |
| Grad-CAM Testing | Heatmap generation and overlay validation |
| API Testing | Request and response validation |
| Database Testing | Storage and retrieval of user and analysis records |
| Integration Testing | Android, Flask, AI model, and Supabase communication |
| Error Handling | Invalid files, missing fields, and unauthorized requests |

Actual accuracy, precision, recall, F1-score, inference time, and integration test results should be added after measuring them on the final implementation.

## Future Enhancements

- Improve model performance through additional training and validation.
- Enhance disease-region visualization and explainability.
- Implement asynchronous model inference for large workloads.
- Add doctor and administrator dashboard functionality.
- Improve historical analysis and patient record visualization.
- Generate downloadable analysis reports.
- Conduct comprehensive testing with independent datasets.
- Evaluate the model using clinically relevant validation procedures.

## Academic Project

**Project Title:** Interactive Chest X-Ray Classification and Visualization Tool

**Domain:** Artificial Intelligence, Machine Learning, Deep Learning, Healthcare Technology

**Purpose:** Academic and research project.

---

## Contributors

Add the names of your project team members here.

- Your Name
- Team Member 2
- Team Member 3
- Team Member 4

## License

This project is intended for academic and educational purposes. Add an appropriate open-source license, such as the MIT License, if you intend to permit reuse and redistribution.

---

**Note:** This project is an experimental academic system and is not intended for clinical diagnosis or treatment decisions.
