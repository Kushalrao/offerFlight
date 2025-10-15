//
//  APIConfiguration.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation

struct APIConfiguration {
    // MARK: - Amadeus API Configuration
    
    // Amadeus API credentials for test environment
    static let amadeusAPIKey = "SuwaoDNLy3TjdZiibLzXc9I25P1nfHY4"
    static let amadeusAPISecret = "10sdEwb4aoF95FLA"
    
    // API Endpoints - Updated to v2 Flight Offers Search API
    static let amadeusBaseURL = "https://test.api.amadeus.com/v2"
    static let amadeusAuthURL = "https://test.api.amadeus.com/v1/security/oauth2/token"
    static let flightOffersEndpoint = "/shopping/flight-offers"
    
    // MARK: - Environment Configuration
    
    enum Environment {
        case test
        case production
        
        var baseURL: String {
            switch self {
            case .test:
                return "https://test.api.amadeus.com/v2"
            case .production:
                return "https://api.amadeus.com/v2"
            }
        }
        
        var authURL: String {
            switch self {
            case .test:
                return "https://test.api.amadeus.com/v1/security/oauth2/token"
            case .production:
                return "https://api.amadeus.com/v1/security/oauth2/token"
            }
        }
    }
    
    static let currentEnvironment: Environment = .test
    
    // MARK: - Validation
    
    static var isValidConfiguration: Bool {
        return !amadeusAPIKey.isEmpty && 
               amadeusAPIKey != "YOUR_API_KEY_HERE" &&
               !amadeusAPISecret.isEmpty && 
               amadeusAPISecret != "YOUR_API_SECRET_HERE"
    }
    
    // MARK: - Helper Methods
    
    static func getAPIKey() -> String {
        guard isValidConfiguration else {
            print("⚠️ Warning: API credentials not configured. Please update APIConfiguration.swift with your Amadeus API credentials.")
            return ""
        }
        return amadeusAPIKey
    }
    
    static func getAPISecret() -> String {
        guard isValidConfiguration else {
            print("⚠️ Warning: API credentials not configured. Please update APIConfiguration.swift with your Amadeus API credentials.")
            return ""
        }
        return amadeusAPISecret
    }
    
    // MARK: - SearchAPI Configuration (for Google Hotels)
    
    static let searchAPIKey = "6cC7Unyz821vkX5RGxasUENL"
    static let searchAPIBaseURL = "https://www.searchapi.io/api/v1/search"
    
    static func getSearchAPIKey() -> String {
        return searchAPIKey
    }
}
