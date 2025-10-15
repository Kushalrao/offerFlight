//
//  HomeViewModel.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation
import MapKit
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var isSearching = false
    @Published var hasSearched = false
    @Published var travelIntent: TravelIntent?
    @Published var results = TravelSearchResults()
    @Published var dictionaries: Dictionaries?
    @Published var originCoords: CLLocationCoordinate2D?
    @Published var destCoords: CLLocationCoordinate2D?
    
    private let openAIService = OpenAIService.shared
    private let flightService = AmadeusAPIService.shared
    private let hotelService = GoogleHotelAPIService.shared
    private let activityService = ActivityAPIService.shared
    private let weatherService = WeatherAPIService.shared
    
    func searchTravel(query: String) async {
        self.isSearching = true
        self.hasSearched = true
        
        print("🔍 Starting search with query: \(query)")
        
        do {
            // Step 1: Parse the query with OpenAI
            print("🤖 Calling OpenAI to parse query...")
            let intent = try await openAIService.parseTravelQuery(query)
            print("✅ OpenAI parsed intent: \(intent)")
            
            self.travelIntent = intent
            
            // Get coordinates for map
            print("🗺️ Fetching coordinates...")
            await fetchCoordinates(for: intent)
            
            self.isSearching = false
            
            // Step 2: Search all APIs in parallel
            print("🚀 Starting API searches...")
            await searchAllAPIs(intent: intent)
            
        } catch {
            print("❌ Search error: \(error)")
            print("❌ Error description: \(error.localizedDescription)")
            if let openAIError = error as? OpenAIError {
                print("❌ OpenAI Error details: \(openAIError)")
            }
            self.isSearching = false
        }
    }
    
    private func fetchCoordinates(for intent: TravelIntent) async {
        let geocoder = CLGeocoder()
        
        // Fetch origin coordinates
        do {
            let originPlacemarks = try await geocoder.geocodeAddressString("\(intent.origin), airport")
            if let location = originPlacemarks.first?.location {
                originCoords = location.coordinate
            }
        } catch {
            print("❌ Geocoding error for origin: \(error)")
        }
        
        // Fetch destination coordinates
        do {
            let destPlacemarks = try await geocoder.geocodeAddressString("\(intent.destination), airport")
            if let location = destPlacemarks.first?.location {
                destCoords = location.coordinate
            }
        } catch {
            print("❌ Geocoding error for destination: \(error)")
        }
    }
    
    private func searchAllAPIs(intent: TravelIntent) async {
        // Search flights, hotels, activities, weather, and insights in parallel
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                await self.searchFlights(intent: intent)
            }
            
            group.addTask {
                await self.searchHotels(intent: intent)
            }
            
            group.addTask {
                await self.searchActivities(intent: intent)
            }
            
            group.addTask {
                await self.fetchWeather(intent: intent)
            }
            
            group.addTask {
                await self.fetchDestinationInsights(intent: intent)
            }
        }
    }
    
    private func searchFlights(intent: TravelIntent) async {
        results.isLoadingFlights = true
        results.flightError = nil
        
        print("✈️ Searching flights: \(intent.originAirportCode) → \(intent.destinationAirportCode)")
        
        var params = FlightSearchParameters()
        params.origin = intent.originAirportCode
        params.destination = intent.destinationAirportCode
        params.departureDate = intent.departureDate
        params.returnDate = intent.returnDate ?? ""
        params.adults = intent.adults
        params.children = intent.children
        params.max = 5 // Limit to 5 results for home view
        
        do {
            let response = try await flightService.searchFlightOffers(parameters: params)
            print("✅ Found \(response.data.count) flights")
            self.results.flights = response.data
            self.dictionaries = response.dictionaries
            self.results.isLoadingFlights = false
        } catch {
            print("❌ Flight search error: \(error.localizedDescription)")
            self.results.flightError = error.localizedDescription
            self.results.isLoadingFlights = false
        }
    }
    
    private func searchHotels(intent: TravelIntent) async {
        results.isLoadingHotels = true
        results.hotelError = nil
        
        print("🏨 Searching hotels in: \(intent.destination)")
        
        var params = GoogleHotelSearchParameters()
        params.query = "Hotels in \(intent.destination)"
        params.checkInDate = intent.departureDate
        params.checkOutDate = intent.returnDate ?? calculateCheckoutDate(from: intent.departureDate)
        params.adults = intent.adults
        params.children = intent.children
        
        do {
            let response = try await hotelService.searchHotels(parameters: params)
            print("✅ Found \(response.properties?.count ?? 0) hotels")
            if let properties = response.properties {
                self.results.hotels = Array(properties.prefix(5)) // Limit to 5
            }
            self.results.isLoadingHotels = false
        } catch {
            print("❌ Hotel search error: \(error.localizedDescription)")
            self.results.hotelError = error.localizedDescription
            self.results.isLoadingHotels = false
        }
    }
    
    private func searchActivities(intent: TravelIntent) async {
        results.isLoadingActivities = true
        results.activityError = nil
        
        print("🗺️ Searching activities...")
        
        // Get coordinates for the destination
        if let coords = destCoords {
            print("📍 Using coordinates: \(coords.latitude), \(coords.longitude)")
            
            var params = ActivitySearchParameters()
            params.latitude = coords.latitude
            params.longitude = coords.longitude
            params.radius = 20
            
            do {
                let response = try await activityService.searchActivities(parameters: params)
                print("✅ Found \(response.data.count) activities")
                self.results.activities = Array(response.data.prefix(5)) // Limit to 5
                self.results.isLoadingActivities = false
            } catch {
                print("❌ Activity search error: \(error.localizedDescription)")
                self.results.activityError = error.localizedDescription
                self.results.isLoadingActivities = false
            }
        } else {
            print("❌ No coordinates available for destination")
            self.results.activityError = "Unable to determine destination location"
            self.results.isLoadingActivities = false
        }
    }
    
    private func calculateCheckoutDate(from checkInDate: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: checkInDate) {
            let checkoutDate = Calendar.current.date(byAdding: .day, value: 3, to: date) ?? date
            return formatter.string(from: checkoutDate)
        }
        
        return checkInDate
    }
    
    private func fetchWeather(intent: TravelIntent) async {
        results.isLoadingWeather = true
        results.weatherError = nil
        
        print("🌤️ Fetching weather for: \(intent.destination)")
        
        // Wait for destination coordinates to be available
        if destCoords == nil {
            // Give geocoding some time to complete
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        }
        
        guard let coords = destCoords else {
            print("❌ No coordinates available for weather")
            self.results.weatherError = "Unable to get location"
            self.results.isLoadingWeather = false
            return
        }
        
        // Determine end date for weather forecast
        let endDate = intent.returnDate ?? calculateCheckoutDate(from: intent.departureDate)
        
        do {
            let forecast = try await weatherService.getWeatherForecast(
                latitude: coords.latitude,
                longitude: coords.longitude,
                startDate: intent.departureDate,
                endDate: endDate
            )
            print("✅ Weather forecast retrieved: \(forecast.count) days")
            self.results.weatherForecast = forecast
            self.results.isLoadingWeather = false
        } catch {
            print("❌ Weather fetch error: \(error.localizedDescription)")
            self.results.weatherError = error.localizedDescription
            self.results.isLoadingWeather = false
        }
    }
    
    private func fetchDestinationInsights(intent: TravelIntent) async {
        results.isLoadingInsights = true
        results.insightsError = nil
        
        print("💡 Fetching destination insights for: \(intent.destination)")
        
        let totalPeople = intent.adults + intent.children
        
        do {
            let insights = try await openAIService.getDestinationInsights(
                destination: intent.destination,
                numberOfPeople: totalPeople
            )
            print("✅ Destination insights retrieved")
            self.results.foodCostInfo = insights.foodCostInfo
            self.results.languageInfo = insights.languageInfo
            self.results.isLoadingInsights = false
        } catch {
            print("❌ Insights fetch error: \(error.localizedDescription)")
            self.results.insightsError = error.localizedDescription
            self.results.isLoadingInsights = false
        }
    }
}

