# ScanSafe.AI

<p align="center">
  <img src="assets/logo.png" alt="ScanSafe.AI Logo" width="120" />
</p>

<p align="center">
  <strong>AI-Powered Ingredient Safety Scanner for Mobile</strong>
</p>

---

## 📌 Overview

**ScanSafe.AI** is a Flutter-based mobile application designed to help consumers evaluate the safety and toxicity of ingredients in everyday consumer products—including food, personal care, baby care, cleaning supplies, supplements, and pet products.

By combining **on-device optical character recognition (OCR)** with cloud-based **Generative AI via the Google Gemini API**, the application extracts ingredient labels directly from packaging photos, evaluates individual chemicals and additives against safety benchmarks, and provides categorized, color-coded safety assessments.

> **Portfolio Showcase Notice**: This repository is shared as a frontend and mobile architecture portfolio project. Prompt templates, Firebase client configuration files, API keys, and private backend configurations are intentionally excluded from this public repository.

---

## 🧠 Generative AI Architecture & Workflow

The application does not train a custom model; rather, it implements an API-based Generative AI workflow utilizing Google's Gemini API:

1. **Image Ingestion**: The user captures a product ingredient label using the device camera (`camera` plugin) or selects an existing photo from their gallery (`image_picker`).
2. **On-Device Text Extraction**: Raw text is recognized locally on the device using **Google ML Kit Text Recognition** (`google_mlkit_text_recognition`), minimizing network bandwidth requirements for image uploads.
3. **Structured AI Evaluation**: Extracted ingredient lists are transmitted to the **Google Gemini API** (`gemini-2.5-pro` model endpoint). The prompt instructs the model to act as a safety analyst across product categories (food, cosmetics, cleaners, etc.), and assign standardized safety classifications:
   - **Good**: Safe, beneficial, or neutral.
   - **Moderate**: Mildly irritating, questionable, or concentration-dependent.
   - **Harmful**: Known allergens, irritants, or toxic compounds.
4. **Caching & Result Presentation**: AI responses are cached in **Cloud Firestore** under the user's account to eliminate redundant API requests for identical scans. 

---

## ✨ Implemented Features

- **On-Device OCR Label Scanning**: High-accuracy text recognition using Google ML Kit.
- **Camera & Gallery Integration**: Custom camera preview interface and gallery image selection.
- **Gemini-Powered Safety Breakdown**: Ingredient-by-ingredient safety labeling and risk assessment.
- **Scan History**: Cloud-synchronized scan history allowing users to review previous scans.
- **Authentication**: User account managed by Firebase Authentication, supports Email/Password and Google Sign-In. 
- **Modern Material 3 Interface**: Clean mobile UI built with custom typography and an onboarding carousel.

---

## 🛠️ Verified Technology Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart SDK `^3.8.1`) |
| **Generative AI** | Google Gemini API (`gemini-2.5-pro` REST endpoint) |
| **Computer Vision / OCR** | Google ML Kit (`google_mlkit_text_recognition`) |
| **Authentication** | Firebase Authentication (`firebase_auth`, `google_sign_in`) |
| **Database & Cache** | Cloud Firestore (`cloud_firestore`) |
| **Hardware & Media** | `camera`, `image_picker`, `path_provider` |
| **Advertising** | Google Mobile Ads (`google_mobile_ads`) |
| **Typography & UI** | Google Fonts (`google_fonts`), `animated_text_kit`, `flutter_spinkit` |

---

## 📈 Project History & Status

The app previously appeared on Google Play as a live production release.

> *“The app reached 5 users through SEO alone, without paid advertising or organic marketing campaigns. I later unpublished it from Google Play due to Gemini API free-tier limitations and limited time to maintain the app.”*

The app is currently unpublished and maintained strictly as a portfolio codebase.

---

## 🔒 Public Repository Exclusions & Setup Constraints

To protect private credentials, intellectual property, and proprietary services, the following assets are excluded from version control:

- **Private AI Prompts & Integration**
- **API Credentials & Environment**
- **Firebase Configuration**
- **Android Signing Keystore**

