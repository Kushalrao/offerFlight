//
//  FlightAwareAPIService.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation

class FlightAwareAPIService {
    static let shared = FlightAwareAPIService()
    
    private let apiKey = FlightAwareConfiguration.apiKey
    private let baseURL = FlightAwareConfiguration.baseURL
    
    private init() {}
    
    // MARK: - Search Flight by Number
    
    func searchFlightByNumber(flightNumber: String, date: Date) async throws -> TrackedFlight {
        // Format: ident/AA123
        let formattedIdent = flightNumber.uppercased().replacingOccurrences(of: " ", with: "")
        
        // Format date for query
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let startDateString = formatter.string(from: date)
        
        // End date should be 1 day after start date (FlightAware requirement)
        let endDate = Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date
        let endDateString = formatter.string(from: endDate)
        
        // Build URL with query parameters
        var components = URLComponents(string: "\(baseURL)/flights/\(formattedIdent)")
        components?.queryItems = [
            URLQueryItem(name: "start", value: startDateString),
            URLQueryItem(name: "end", value: endDateString)
        ]
        
        guard let url = components?.url else {
            throw FlightAwareError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-apikey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        print("🛫 FlightAware Request: \(url.absoluteString)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FlightAwareError.invalidResponse
        }
        
        print("🛫 FlightAware Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ FlightAware Error: \(errorMessage)")
            throw FlightAwareError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let flightResponse = try JSONDecoder().decode(FlightAwareResponse.self, from: data)
        
        guard let flights = flightResponse.flights, !flights.isEmpty else {
            throw FlightAwareError.noFlightFound
        }
        
        let flight = flights.first!
        
        print("✅ Flight found: \(flight.ident ?? "Unknown")")
        
        return flight
    }
    
    // MARK: - Get Flight Track (Path)
    
    func getFlightTrack(faFlightId: String) async throws -> [FlightPosition] {
        let urlString = "\(baseURL)/flights/\(faFlightId)/track"
        
        guard let url = URL(string: urlString) else {
            throw FlightAwareError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-apikey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        print("🗺️ FlightAware Track Request: \(url.absoluteString)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FlightAwareError.invalidResponse
        }
        
        print("🗺️ FlightAware Track Status: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ FlightAware Track Error: \(errorMessage)")
            throw FlightAwareError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let trackResponse = try JSONDecoder().decode(FlightTrackResponse.self, from: data)
        
        let positions = trackResponse.positions ?? []
        print("✅ Track retrieved: \(positions.count) positions")
        
        return positions
    }
    
    // MARK: - Get Flight Position (Latest)
    
    func getFlightPosition(faFlightId: String) async throws -> FlightPosition {
        let urlString = "\(baseURL)/flights/\(faFlightId)/position"
        
        guard let url = URL(string: urlString) else {
            throw FlightAwareError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-apikey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        print("📍 FlightAware Position Request: \(url.absoluteString)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FlightAwareError.invalidResponse
        }
        
        print("📍 FlightAware Position Status: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ FlightAware Position Error: \(errorMessage)")
            throw FlightAwareError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let position = try JSONDecoder().decode(FlightPosition.self, from: data)
        
        print("✅ Position retrieved: \(position.latitude ?? 0), \(position.longitude ?? 0)")
        
        return position
    }
}

// MARK: - FlightAware Errors

enum FlightAwareError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int, String)
    case noFlightFound
    case noTrackingData
    case invalidAPIKey
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid FlightAware API URL"
        case .invalidResponse:
            return "Invalid response from FlightAware"
        case .serverError(let code, let message):
            return "FlightAware Error \(code): \(message)"
        case .noFlightFound:
            return "No flight found for this flight number and date. This flight may not operate on the selected date, or the flight number may be incorrect. Please check the airline's schedule or try a different date."
        case .noTrackingData:
            return "No tracking data available for this flight"
        case .invalidAPIKey:
            return "Invalid FlightAware API key. Please check your configuration."
        }
    }
}

