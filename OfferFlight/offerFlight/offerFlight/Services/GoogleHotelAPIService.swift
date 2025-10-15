//
//  GoogleHotelAPIService.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation
import Combine

class GoogleHotelAPIService: ObservableObject {
    static let shared = GoogleHotelAPIService()
    
    private let baseURL = APIConfiguration.searchAPIBaseURL
    private let apiKey = APIConfiguration.getSearchAPIKey()
    
    private init() {}
    
    // MARK: - Hotel Search
    
    func searchHotels(parameters: GoogleHotelSearchParameters) async throws -> GoogleHotelsResponse {
        guard !apiKey.isEmpty && apiKey != "YOUR_SEARCHAPI_KEY_HERE" else {
            throw GoogleHotelAPIError.invalidAPIKey
        }
        
        guard let url = URL(string: baseURL) else {
            throw GoogleHotelAPIError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        var queryItems = parameters.toQueryItems()
        queryItems.append(URLQueryItem(name: "api_key", value: apiKey))
        components?.queryItems = queryItems
        
        guard let finalURL = components?.url else {
            throw GoogleHotelAPIError.invalidURL
        }
        
        print("🏨 Google Hotels API Request URL: \(finalURL)")
        print("🏨 Query Parameters: \(queryItems)")
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw GoogleHotelAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🏨 HTTP Status Code: \(httpResponse.statusCode)")
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 400:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Invalid parameters"
            print("❌ 400 Error: \(errorMessage)")
            throw GoogleHotelAPIError.serverError(400, "Invalid parameters: \(errorMessage)")
        case 401:
            throw GoogleHotelAPIError.invalidAPIKey
        case 404:
            throw GoogleHotelAPIError.noResults
        case 500:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
            print("❌ 500 Error: \(errorMessage)")
            throw GoogleHotelAPIError.serverError(500, "Server error: \(errorMessage)")
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ \(httpResponse.statusCode) Error: \(errorMessage)")
            throw GoogleHotelAPIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
        
        do {
            let decoder = JSONDecoder()
            let hotelsResponse = try decoder.decode(GoogleHotelsResponse.self, from: data)
            print("✅ Successfully decoded hotel response with \(hotelsResponse.properties?.count ?? 0) results")
            return hotelsResponse
        } catch {
            print("❌ Decoding error: \(error)")
            print("❌ Response data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            
            if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) {
                print("❌ Raw JSON structure: \(jsonObject)")
            }
            
            throw GoogleHotelAPIError.decodingError
        }
    }
}




