# OfferFlight ✈️

A comprehensive iOS travel app built with SwiftUI that provides flight tracking, hotel search, weather information, and activity recommendations.

## Features

- 🛫 **Flight Tracking**: Real-time flight tracking using FlightAware API
- 🏨 **Hotel Search**: Find and compare hotels with Google Places API
- 🌤️ **Weather Information**: Current weather and forecasts
- 🎯 **Activity Search**: Discover local activities and attractions
- 📱 **Modern UI**: Beautiful SwiftUI interface with responsive design

## Prerequisites

- iOS 15.0+
- Xcode 15.0+
- Swift 5.9+

## Setup

### 1. Clone the Repository

```bash
git clone https://github.com/Kushalrao/offerFlight.git
cd offerFlight
```

### 2. API Keys Configuration

1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

2. Get your API keys from the following services:
   - **FlightAware**: [Get API Key](https://flightaware.com/aeroapi/)
   - **OpenAI**: [Get API Key](https://platform.openai.com/api-keys)
   - **Amadeus**: [Get API Keys](https://developers.amadeus.com/)
   - **Google Places**: [Get API Key](https://developers.google.com/maps/documentation/places/web-service/get-api-key)
   - **OpenWeather**: [Get API Key](https://openweathermap.org/api)

3. Replace the placeholder API keys in the configuration files:
   - `offerFlight/Configuration/FlightAwareConfiguration.swift`
   - `offerFlight/Configuration/OpenAIConfiguration.swift`
   - `offerFlight/Configuration/APIConfiguration.swift`

### 3. Build and Run

1. Open `offerFlight.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

## Project Structure

```
offerFlight/
├── Configuration/          # API configuration files
├── Models/                # Data models
├── Services/              # API service classes
├── ViewModels/            # MVVM view models
├── Views/                 # SwiftUI views
└── Assets.xcassets/       # App assets
```

## Recent Updates

- ✅ Fixed FlightAware API authentication issues
- ✅ Improved error handling for flight search
- ✅ Enhanced user feedback for empty results
- ✅ Added comprehensive flight tracking functionality
- ✅ Integrated hotel search and weather services

## API Services

### FlightAware
- Real-time flight tracking
- Flight status updates
- Route information

### Amadeus
- Flight search and booking
- Airport and airline data

### Google Places
- Hotel search and details
- Location-based services

### OpenAI
- AI-powered recommendations
- Natural language processing

### OpenWeather
- Weather forecasts
- Current conditions

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

If you encounter any issues or have questions, please open an issue on GitHub.

---

Built with ❤️ using SwiftUI