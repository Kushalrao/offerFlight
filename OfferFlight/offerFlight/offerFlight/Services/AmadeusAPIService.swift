//
//  AmadeusAPIService.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation
import Combine

class AmadeusAPIService: ObservableObject {
    static let shared = AmadeusAPIService()
    
    private let baseURL = APIConfiguration.currentEnvironment.baseURL
    private let apiKey = APIConfiguration.getAPIKey()
    private let apiSecret = APIConfiguration.getAPISecret()
    
    private var accessToken: String?
    private var tokenExpiry: Date?
    
    private init() {}
    
    // MARK: - Authentication
    
    private func authenticate() async throws -> String {
        // Check if we have a valid token
        if let token = accessToken, 
           let expiry = tokenExpiry, 
           expiry > Date() {
            print("✅ Using cached token")
            return token
        }
        
        print("🔐 Requesting new authentication token...")
        print("🔐 API Key: \(apiKey)")
        print("🔐 API Secret: \(apiSecret.isEmpty ? "EMPTY" : "SET")")
        
        // Request new token
        guard let url = URL(string: APIConfiguration.currentEnvironment.authURL) else {
            throw FlightAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "grant_type=client_credentials&client_id=\(apiKey)&client_secret=\(apiSecret)"
        request.httpBody = body.data(using: .utf8)
        
        print("🔐 Auth URL: \(url)")
        print("🔐 Auth Body: \(body)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FlightAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🔐 Auth Status Code: \(httpResponse.statusCode)")
        print("🔐 Auth Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication failed"
            throw FlightAPIError.serverError(httpResponse.statusCode, "Authentication failed: \(errorMessage)")
        }
        
        struct TokenResponse: Codable {
            let access_token: String
            let token_type: String
            let expires_in: Int
        }
        
        let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
        
        // Store token and expiry
        accessToken = tokenResponse.access_token
        tokenExpiry = Date().addingTimeInterval(TimeInterval(tokenResponse.expires_in))
        
        print("✅ Authentication successful, token expires in \(tokenResponse.expires_in) seconds")
        return tokenResponse.access_token
    }
    
        // MARK: - Flight Offers Search (v2 API)
        
        func searchFlightOffers(parameters: FlightSearchParameters) async throws -> FlightOffersResponse {
        let token = try await authenticate()
        
        // Use Flight Offers Search API instead of Flight Dates API for better coverage
        guard let url = URL(string: "\(baseURL)/shopping/flight-offers") else {
            throw FlightAPIError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = parameters.queryParameters
        
        guard let finalURL = components?.url else {
            throw FlightAPIError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        // Debug: Print the request URL
        print("🔍 API Request URL: \(finalURL)")
        print("🔍 Query Parameters: \(parameters.queryParameters)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FlightAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        // Debug: Print response details
        print("🔍 HTTP Status Code: \(httpResponse.statusCode)")
        print("🔍 Response Data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 400:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Invalid parameters"
            print("❌ 400 Error: \(errorMessage)")
            throw FlightAPIError.serverError(400, "Invalid parameters: \(errorMessage)")
        case 404:
            let errorMessage = String(data: data, encoding: .utf8) ?? "No results"
            print("❌ 404 Error: \(errorMessage)")
            throw FlightAPIError.noResults
        case 500:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
            print("❌ 500 Error: \(errorMessage)")
            throw FlightAPIError.serverError(500, "Server error: \(errorMessage)")
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ \(httpResponse.statusCode) Error: \(errorMessage)")
            throw FlightAPIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
        
            do {
                let flightOffersResponse = try JSONDecoder().decode(FlightOffersResponse.self, from: data)
                print("✅ Successfully decoded response with \(flightOffersResponse.data.count) results")
                return flightOffersResponse
            } catch {
                print("❌ Decoding error: \(error)")
                print("❌ Response data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
                throw FlightAPIError.decodingError
            }
    }
    
    // MARK: - Popular Airport Codes (for demo purposes)
    
    static let popularAirports = [
        "MAD": "Madrid",
        "BCN": "Barcelona",
        "MUC": "Munich",
        "FRA": "Frankfurt",
        "LHR": "London Heathrow",
        "CDG": "Paris Charles de Gaulle",
        "FCO": "Rome",
        "AMS": "Amsterdam",
        "ZUR": "Zurich",
        "VIE": "Vienna",
        "BRU": "Brussels",
        "CPH": "Copenhagen",
        "ARN": "Stockholm",
        "OSL": "Oslo",
        "HEL": "Helsinki",
        "DUB": "Dublin",
        "LIS": "Lisbon",
        "ATH": "Athens",
        "IST": "Istanbul",
        "JFK": "New York JFK",
        "LAX": "Los Angeles",
        "SFO": "San Francisco",
        "ORD": "Chicago",
        "MIA": "Miami",
        "BOS": "Boston",
        "SEA": "Seattle",
        "DEN": "Denver",
        "ATL": "Atlanta",
        "DFW": "Dallas",
        "PHX": "Phoenix"
    ]
}
