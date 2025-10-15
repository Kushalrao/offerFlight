//
//  TravelSearchModels.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation

// MARK: - OpenAI Request/Response Models

struct OpenAIChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let temperature: Double
    let responseFormat: ResponseFormat?
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case responseFormat = "response_format"
    }
    
    struct ResponseFormat: Codable {
        let type: String
    }
}

struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIChatResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let choices: [Choice]
    
    struct Choice: Codable {
        let index: Int
        let message: ChatMessage
        let finishReason: String?
        
        enum CodingKeys: String, CodingKey {
            case index, message
            case finishReason = "finish_reason"
        }
    }
}

// MARK: - Parsed Travel Intent

struct TravelIntent: Codable {
    let origin: String
    let originAirportCode: String
    let destination: String
    let destinationAirportCode: String
    let departureDate: String
    let returnDate: String?
    let adults: Int
    let children: Int
    
    var isValid: Bool {
        return !origin.isEmpty &&
               !originAirportCode.isEmpty &&
               !destination.isEmpty &&
               !destinationAirportCode.isEmpty &&
               !departureDate.isEmpty &&
               adults > 0
    }
}

// MARK: - Combined Search Results

struct TravelSearchResults {
    var flights: [FlightOffer] = []
    var hotels: [GoogleHotelProperty] = []
    var activities: [Activity] = []
    var weatherForecast: [DailyWeather] = []
    var foodCostInfo: String?
    var languageInfo: String?
    var isLoadingFlights: Bool = false
    var isLoadingHotels: Bool = false
    var isLoadingActivities: Bool = false
    var isLoadingWeather: Bool = false
    var isLoadingInsights: Bool = false
    var flightError: String?
    var hotelError: String?
    var activityError: String?
    var weatherError: String?
    var insightsError: String?
}



