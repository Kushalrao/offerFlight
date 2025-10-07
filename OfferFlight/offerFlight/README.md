# OfferFlight - Cheapest Flight Date Search

A SwiftUI iOS app that helps users find the cheapest flight dates using the Amadeus Flight Cheapest Date Search API.

## Features

- **Flight Date Search**: Find the cheapest flight dates between any two airports
- **Flexible Search Options**: 
  - Round-trip or one-way flights
  - Date ranges for departure
  - Trip duration (for round-trip)
  - Direct flights only filter
  - Maximum price filter
  - Multiple result grouping options (Date, Duration, Week)
- **Airport Selection**: Easy airport picker with popular destinations
- **Modern UI**: Clean, intuitive interface with real-time search results
- **Error Handling**: Comprehensive error handling and user feedback

## Setup Instructions

### 1. Get Amadeus API Credentials

1. Visit [Amadeus Developers](https://developers.amadeus.com/)
2. Create an account and register a new application
3. Get your API Key and API Secret from the dashboard

### 2. Configure API Credentials

1. Open `offerFlight/Configuration/APIConfiguration.swift`
2. Replace the placeholder values:
   ```swift
   static let amadeusAPIKey = "YOUR_ACTUAL_API_KEY"
   static let amadeusAPISecret = "YOUR_ACTUAL_API_SECRET"
   ```

### 3. Build and Run

1. Open `offerFlight.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

## API Documentation

This app uses the Amadeus Flight Cheapest Date Search API:

- **Endpoint**: `GET /v1/shopping/flight-dates`
- **Base URL**: `https://test.api.amadeus.com/v1` (test environment)
- **Authentication**: OAuth 2.0 Client Credentials

### Supported Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `origin` | String | Yes | IATA code of origin airport |
| `destination` | String | Yes | IATA code of destination airport |
| `departureDate` | String | No | Single date or range (YYYY-MM-DD) |
| `oneWay` | Boolean | No | true for one-way, false for round-trip |
| `duration` | String | No | Trip duration in days (range supported) |
| `nonStop` | Boolean | No | true for direct flights only |
| `maxPrice` | Integer | No | Maximum price filter |
| `viewBy` | String | No | Result grouping (DATE, DURATION, WEEK) |

### Example Request

```
GET https://test.api.amadeus.com/v1/shopping/flight-dates
?origin=MAD
&destination=MUC
&departureDate=2025-10-01,2025-10-31
&oneWay=false
&duration=3,7
&nonStop=true
&maxPrice=200
&viewBy=DURATION
```

## Project Structure

```
offerFlight/
├── Models/
│   └── FlightDateModels.swift          # Data models for API responses
├── Services/
│   └── AmadeusAPIService.swift         # API service layer
├── Views/
│   ├── FlightSearchView.swift          # Main search interface
│   └── FlightDateCard.swift            # Flight result card component
├── Configuration/
│   └── APIConfiguration.swift          # API configuration and credentials
├── ContentView.swift                   # Main app view
└── offerFlightApp.swift               # App entry point
```

## Key Components

### FlightSearchView
- Main search interface with all parameter inputs
- Airport picker with popular destinations
- Real-time search with loading states
- Error handling and result display

### AmadeusAPIService
- OAuth 2.0 authentication handling
- API request management
- Token caching and refresh
- Error handling and response parsing

### FlightDateCard
- Individual flight result display
- Price, dates, and route information
- Action buttons for detailed offers

## Error Handling

The app handles various error scenarios:
- Network connectivity issues
- Invalid API credentials
- Invalid search parameters
- No results found
- Server errors

## Popular Airports

The app includes a curated list of popular airports for easy selection:
- European airports (MAD, BCN, MUC, FRA, LHR, CDG, etc.)
- US airports (JFK, LAX, SFO, ORD, MIA, etc.)
- Major international hubs

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+
- Valid Amadeus API credentials

## License

This project is for educational purposes. Please ensure you comply with Amadeus API terms of service when using their services.

## Support

For issues related to:
- **Amadeus API**: Contact Amadeus support
- **App functionality**: Check the configuration and API credentials
- **iOS development**: Refer to Apple's documentation
