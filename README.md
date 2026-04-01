# Sannicle

Sannicle is a mobile application developed with Flutter that delivers AI-powered geopolitical news briefings with a unique vintage newspaper aesthetic. The app is designed for a single user, providing a curated daily experience with a strictly local-first architecture (no backend databases).

<div align="center">
  <p><em>"for my mammacita &lt;3"</em></p>
</div>

## Key Features

- **Vintage Design System**: Uses custom typography (OldEnglishTextMT and Clarendon) with a classic "newspaper" color palette. All article images are strictly filtered to grayscale to maintain the vintage print aesthetic.
- **AI-Powered Summarization**: Integrates the Groq API (llama3-70b/mixtral-8x7b) securely configured via `.env` to transform raw news into neutral, analytical, vintage-editorial summaries.
- **Curated Content**: Fetches news from NewsData.io and Reddit, strictly limiting the edition to the top 5 articles per day.
- **Strict Edition Management**: Features two global editions daily (Morning at 7 AM and Evening at 7 PM) with a 12-hour refresh cycle to minimize information overload.
- **Advanced AI Voice & Audio**: Integrated Text-to-Speech (TTS) with a natural UK English accent via `flutter_tts`, controllable via a globally-scoped audio MiniPlayer.
- **Local-First Caching**: Powerful offline capabilities with `shared_preferences`, ensuring API usage is strictly limited to twice per day.
- **Personalized Onboarding**: Features personalized first-run birthday notifications.

## Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod (`flutter_riverpod`)
- **Navigation**: GoRouter (`go_router`)
- **API Integration**: HTTP (`http`), Groq API, NewsData.io API
- **Environment**: `flutter_dotenv` for secure `.env` key management
- **Local Storage**: `shared_preferences`
- **Audio & TTS**: `audio_service`, `audio_session`, `flutter_tts`
- **Notifications**: `flutter_local_notifications`, `timezone`

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version recommended)
- API keys for [Groq](https://groq.com/) and [NewsData.io](https://newsdata.io/)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository_url>
   cd sannicle
   ```

2. Install the required dependencies:
   ```bash
   flutter pub get
   ```

3. Create a `.env` file in the root directory and add your API keys:
   ```env
   GROQ_API_KEY=your_groq_api_key_here
   NEWSDATA_API_KEY=your_newsdata_api_key_here
   ```

4. Run the project:
   ```bash
   flutter run
   ```

## Development Status
Sannicle is actively maintained and currently features its fully localized architecture, robust AI summarization, persistent global MiniPlayer, and striking vintage visual style.
