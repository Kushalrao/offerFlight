//
//  FlightAwareConfiguration.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation

struct FlightAwareConfiguration {
    // Replace with your actual FlightAware API key
    static let apiKey = "YOUR_FLIGHTAWARE_API_KEY_HERE"
    static let baseURL = "https://aeroapi.flightaware.com/aeroapi"
    static let apiVersion = "v4"
    
    static var flightsEndpoint: String {
        return "\(baseURL)/flights"
    }
    
    static var trackEndpoint: String {
        return "\(baseURL)/flights/{id}/track"
    }
    
    static var positionEndpoint: String {
        return "\(baseURL)/flights/{id}/position"
    }
}

