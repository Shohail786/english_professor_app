# English Professor

The chat can use on-device text extracted from screenshots/photos and local
`.txt`, `.md`, `.pdf`, `.doc`, and `.docx` files. Choose a photo from the
gallery or take one with the camera; image text is read with on-device OCR.
Document text extraction is also performed locally. Chat history is saved on
the device so previous conversations can be reopened, continued, or deleted.
The context window can be set to 512, 1024, or 2048 tokens from the home
screen; changing it reloads the local model, and larger sizes use more memory.

The local model is text-only: images are used for their visible text, not for
visual details. PDFs need selectable text; for scanned pages, attach an image
of the page instead. Files larger than 20 MiB are not accepted, and only the
first 1,800 extracted characters are included in a prompt to fit the model's
context window.

The Translator button uses Google ML Kit on-device translation for English,
Urdu, Hindi, Arabic, Spanish, French, and Chinese. ML Kit may download the
selected language models the first time; translation then works offline.

Offline-first English learning assistant powered by a locally downloaded GGUF model.

## Getting Started

To run the app, connect an Android device or emulator and use `flutter run`.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
