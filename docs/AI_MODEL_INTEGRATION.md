# AI model integration

Implement the `AIProvider` contract in `backend/app/ai/provider.py`:
- `load_model()`
- `predict(image, analysis_id)`
- `generate_gradcam(image, prediction)`
- `get_model_metadata()`
- `health_check()`

Place model weights outside version control and configure a model path via environment variables. Document architecture, library versions, input size, color channels, normalization, label mapping, multiclass vs multilabel task, thresholds, and model version. Add unit tests for preprocessing and output interpretation.

The current mock provider returns constant synthetic scores and ignores the image. It is suitable only for UI/API development. Grad-CAM is unavailable until a compatible model and target layer are configured. Never infer severity from confidence scores; current severity output is `NOT_AVAILABLE`.
