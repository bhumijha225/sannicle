# Sannicle Project Context

Sannicle is a mobile application developed with Flutter that delivers AI-powered geopolitical news briefings with a unique vintage newspaper aesthetic. The app is designed for a single user, providing a curated daily experience with a strictly local-first architecture (no backend databases like Firebase).

## Core Purpose
The goal of Sannicle is to provide a focused, high-quality news experience that minimizes information overload by strictly limiting the number of articles and presenting them in a visually stunning, old-world style.

## Key Features
- **Vintage Design System**: Uses custom typography (OldEnglishTextMT and Clarendon) with a "newspaper" color palette, including support for light and dark modes. All article images are strictly filtered to grayscale to maintain the vintage print aesthetic.
- **AI-Powered Summarization**: Uses the Groq API (llama3-70b/mixtral-8x7b) securely configured via `.env` to transform raw news into neutral, analytical, vintage-editorial summaries. Geopolitical terminology is intentionally stripped to focus on objective reporting.
- **Curated Content**: Fetches news from NewsData.io (Primary) and Reddit (Secondary), curating the top 5 articles based on impact and relevance.
- **Strict Edition Management**: Displays exactly 5 articles per edition, with two editions daily (Morning at 7 AM and Evening at 7 PM), synchronized globally with a 12-hour refresh cycle. 
- **Enhanced UI Architecture**:
    - **HomeScreen**: Focused on headlines and grayscale images for a high-impact, clean overview.
    - **Article Page**: Detailed analysis including "Why It Matters" and "Key Points" sections.
    - **Custom Footer**: Enforces the required "for my mammacita <3" signature across the app.
- **Advanced AI Voice & Audio**: Integrated Text-to-Speech (TTS) with a natural UK English accent via `flutter_tts`. The AI narrator strictly matches the article content and heading without additions. A globally scoped MiniPlayer controls audio (`audio_service`, `audio_session`) continuously across screens.
- **Local-First Caching**: Robust caching with `shared_preferences`, tracking edition IDs to strictly limit API usage to twice per day.
- **Personalized Onboarding**: Features a personalized first-run birthday notification configured via `flutter_local_notifications` and `timezone`.

## Tech Stack
- **Framework**: Flutter
- **State Management**: Riverpod (`flutter_riverpod`)
- **Navigation**: GoRouter (`go_router`)
- **API Integration**: HTTP (`http`), Groq API, NewsData.io API
- **Environment**: `flutter_dotenv` for secure `.env` key management
- **Local Storage**: `shared_preferences`
- **Audio & TTS**: `audio_service`, `audio_session`, `flutter_tts` (UK Accent)
- **Notifications**: `flutter_local_notifications`, `timezone`
- **Aesthetics & UI**: `cached_network_image`, `flutter_launcher_icons` (custom vintage app icon), `intl`

## Project Structure
- `lib/core`: Contains the design system (`theme.dart`), constants, routing (`router.dart`), and API configuration.
- `lib/features`: Organized by feature screens (splash, home, article, settings, audio, about).
- `lib/models`: Defines `ArticleModel` and `EditionModel` for structured news management.
- `lib/services`:
    - `news_service.dart`: Data fetching from NewsData.io and Reddit.
    - `curation_service.dart`: Keyword scoring and deduplication.
    - `summarization_service.dart`: Groq AI integration for vintage rewriting.
    - `edition_manager.dart`: Timing and caching orchestration for the 12-hour cycle.
    - `audio_handler.dart`: Custom TTS and system audio control for the MiniPlayer.
    - `notification_service.dart`: Handles the personalized birthday and daily edition notifications.
- `lib/shared`: Reusable UI components like the MiniPlayer and NewspaperHeader.

## Development Status
The core application is fully operational and production-ready. The architecture has successfully transitioned exclusively to local storage (`shared_preferences`) alongside direct HTTP calls and the Groq API. All required features, including the 5-article limit, 12-hour refresh cycle, grayscale imagery, focused AI narration, personalized local notifications, and custom app icon generation, are completely finalized and stable.
