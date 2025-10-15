//
//  OpenAIService.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation

class OpenAIService {
    static let shared = OpenAIService()
    
    private let apiKey = OpenAIConfiguration.apiKey
    private let baseURL = OpenAIConfiguration.baseURL
    private let model = OpenAIConfiguration.model
    
    private init() {}
    
    func parseTravelQuery(_ query: String) async throws -> TravelIntent {
        let systemPrompt = """
        You are a travel assistant that extracts travel information from user queries.
        Extract the following information and return ONLY a valid JSON object with these exact fields:
        {
            "origin": "city name of departure",
            "originAirportCode": "3-letter IATA code",
            "destination": "city name of arrival",
            "destinationAirportCode": "3-letter IATA code",
            "departureDate": "YYYY-MM-DD format",
            "returnDate": "YYYY-MM-DD format or null if one-way",
            "adults": number of adults (default 1),
            "children": number of children (default 0)
        }
        
        Important rules:
        - Use valid IATA airport codes for major airports
        - If dates are relative (e.g., "next week"), calculate from today: \(Date().formatted(.iso8601.year().month().day()))
        - If no specific date mentioned, use tomorrow as departure
        - If return date not mentioned but seems like round trip, add 7 days to departure
        - Adults should be at least 1
        - Return ONLY the JSON object, no additional text
        """
        
        let messages = [
            ChatMessage(role: "system", content: systemPrompt),
            ChatMessage(role: "user", content: query)
        ]
        
        let request = OpenAIChatRequest(
            model: model,
            messages: messages,
            temperature: 0.3,
            responseFormat: OpenAIChatRequest.ResponseFormat(type: "json_object")
        )
        
        guard let url = URL(string: baseURL) else {
            throw OpenAIError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        print("🤖 OpenAI Request: \(query)")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }
        
        print("🤖 OpenAI Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ OpenAI Error: \(errorMessage)")
            throw OpenAIError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let chatResponse = try JSONDecoder().decode(OpenAIChatResponse.self, from: data)
        
        guard let messageContent = chatResponse.choices.first?.message.content else {
            throw OpenAIError.noResponse
        }
        
        print("🤖 OpenAI Response: \(messageContent)")
        
        // Parse the JSON response from GPT
        guard let jsonData = messageContent.data(using: .utf8) else {
            throw OpenAIError.decodingError
        }
        
        let travelIntent = try JSONDecoder().decode(TravelIntent.self, from: jsonData)
        
        print("✅ Parsed Travel Intent: \(travelIntent)")
        
        return travelIntent
    }
    
    func getDestinationInsights(destination: String, numberOfPeople: Int) async throws -> DestinationInsights {
        let systemPrompt = """
        You are a travel assistant providing practical information about destinations.
        Return ONLY a valid JSON object with these exact fields:
        {
            "foodCostInfo": "Brief estimate of average daily food cost for eating out for the number of people mentioned (e.g., '$50-80 per day for 2 people')",
            "languageInfo": "Main languages spoken at this destination (e.g., 'Spanish, Catalan')"
        }
        
        Keep responses concise and practical. Return ONLY the JSON object, no additional text.
        """
        
        let userPrompt = "Destination: \(destination), Number of people: \(numberOfPeople)"
        
        let messages = [
            ChatMessage(role: "system", content: systemPrompt),
            ChatMessage(role: "user", content: userPrompt)
        ]
        
        let request = OpenAIChatRequest(
            model: model,
            messages: messages,
            temperature: 0.3,
            responseFormat: OpenAIChatRequest.ResponseFormat(type: "json_object")
        )
        
        guard let url = URL(string: baseURL) else {
            throw OpenAIError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        print("🤖 OpenAI Insights Request for: \(destination)")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }
        
        print("🤖 OpenAI Insights Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ OpenAI Insights Error: \(errorMessage)")
            throw OpenAIError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let chatResponse = try JSONDecoder().decode(OpenAIChatResponse.self, from: data)
        
        guard let messageContent = chatResponse.choices.first?.message.content else {
            throw OpenAIError.noResponse
        }
        
        print("🤖 OpenAI Insights Response: \(messageContent)")
        
        // Parse the JSON response from GPT
        guard let jsonData = messageContent.data(using: .utf8) else {
            throw OpenAIError.decodingError
        }
        
        let insights = try JSONDecoder().decode(DestinationInsights.self, from: jsonData)
        
        print("✅ Parsed Destination Insights: \(insights)")
        
        return insights
    }
}

// MARK: - Destination Insights Model

struct DestinationInsights: Codable {
    let foodCostInfo: String
    let languageInfo: String
}

// MARK: - OpenAI Errors

enum OpenAIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int, String)
    case noResponse
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid OpenAI API URL"
        case .invalidResponse:
            return "Invalid response from OpenAI"
        case .serverError(let code, let message):
            return "OpenAI Error \(code): \(message)"
        case .noResponse:
            return "No response from OpenAI"
        case .decodingError:
            return "Failed to decode OpenAI response"
        }
    }
}

