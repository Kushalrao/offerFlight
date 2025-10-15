//
//  HotelAPIService.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation
import Combine

class HotelAPIService: ObservableObject {
    static let shared = HotelAPIService()
    
    private let baseURL = "https://test.api.amadeus.com/v3"
    private let hotelListBaseURL = "https://test.api.amadeus.com/v1"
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
            print("✅ Using cached token for hotels")
            return token
        }
        
        print("🔐 Requesting new authentication token for hotels...")
        
        // Request new token
        guard let url = URL(string: "https://test.api.amadeus.com/v1/security/oauth2/token") else {
            throw HotelAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "grant_type=client_credentials&client_id=\(apiKey)&client_secret=\(apiSecret)"
        request.httpBody = body.data(using: .utf8)
        
        print("🔐 Auth URL: \(url)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HotelAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🔐 Auth Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication failed"
            throw HotelAPIError.serverError(httpResponse.statusCode, "Authentication failed: \(errorMessage)")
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
        
        print("✅ Authentication successful for hotels, token expires in \(tokenResponse.expires_in) seconds")
        return tokenResponse.access_token
    }
    
    // MARK: - Hotel List Search (by city or location)
    
    func searchHotelsByCity(parameters: HotelListSearchParameters) async throws -> HotelListResponse {
        let token = try await authenticate()
        
        guard let url = URL(string: "\(hotelListBaseURL)/reference-data/locations/hotels/by-city") else {
            throw HotelAPIError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = parameters.queryParameters
        
        guard let finalURL = components?.url else {
            throw HotelAPIError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        print("🏨 Hotel List API Request URL: \(finalURL)")
        print("🏨 Query Parameters: \(parameters.queryParameters)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HotelAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🏨 Hotel List HTTP Status Code: \(httpResponse.statusCode)")
        print("🏨 Hotel List Response Data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 400:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Invalid parameters"
            print("❌ 400 Error: \(errorMessage)")
            throw HotelAPIError.serverError(400, "Invalid parameters: \(errorMessage)")
        case 404:
            let errorMessage = String(data: data, encoding: .utf8) ?? "No results"
            print("❌ 404 Error: \(errorMessage)")
            throw HotelAPIError.noResults
        case 500:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
            print("❌ 500 Error: \(errorMessage)")
            throw HotelAPIError.serverError(500, "Server error: \(errorMessage)")
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ \(httpResponse.statusCode) Error: \(errorMessage)")
            throw HotelAPIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
        
        do {
            let hotelListResponse = try JSONDecoder().decode(HotelListResponse.self, from: data)
            print("✅ Successfully decoded hotel list response with \(hotelListResponse.data.count) results")
            return hotelListResponse
        } catch {
            print("❌ Decoding error: \(error)")
            print("❌ Response data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            
            if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) {
                print("❌ Raw JSON structure: \(jsonObject)")
            }
            
            throw HotelAPIError.decodingError
        }
    }
    
    // MARK: - Hotel Search
    
    func searchHotels(parameters: HotelSearchParameters) async throws -> HotelSearchResponse {
        let token = try await authenticate()
        
        guard let url = URL(string: "\(baseURL)/shopping/hotel-offers") else {
            throw HotelAPIError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = parameters.queryParameters
        
        guard let finalURL = components?.url else {
            throw HotelAPIError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        // Debug: Print the request URL
        print("🏨 Hotels API Request URL: \(finalURL)")
        print("🏨 Query Parameters: \(parameters.queryParameters)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HotelAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        // Debug: Print response details
        print("🏨 HTTP Status Code: \(httpResponse.statusCode)")
        print("🏨 Response Data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 400:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Invalid parameters"
            print("❌ 400 Error: \(errorMessage)")
            throw HotelAPIError.serverError(400, "Invalid parameters: \(errorMessage)")
        case 404:
            let errorMessage = String(data: data, encoding: .utf8) ?? "No results"
            print("❌ 404 Error: \(errorMessage)")
            throw HotelAPIError.noResults
        case 500:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
            print("❌ 500 Error: \(errorMessage)")
            throw HotelAPIError.serverError(500, "Server error: \(errorMessage)")
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ \(httpResponse.statusCode) Error: \(errorMessage)")
            throw HotelAPIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
        
        do {
            let hotelResponse = try JSONDecoder().decode(HotelSearchResponse.self, from: data)
            print("✅ Successfully decoded hotel response with \(hotelResponse.data.count) results")
            return hotelResponse
        } catch {
            print("❌ Decoding error: \(error)")
            print("❌ Response data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            
            // Try to decode as a more flexible structure to see what we're getting
            if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) {
                print("❌ Raw JSON structure: \(jsonObject)")
            }
            
            throw HotelAPIError.decodingError
        }
    }
    
    // MARK: - Get Single Hotel Offer
    
    func getHotelOffer(offerId: String) async throws -> HotelOffers {
        let token = try await authenticate()
        
        guard let url = URL(string: "\(baseURL)/shopping/hotel-offers/\(offerId)") else {
            throw HotelAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        print("🏨 Get Hotel Offer URL: \(url)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HotelAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🏨 Get Hotel Offer Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Hotel offer not found"
            throw HotelAPIError.serverError(httpResponse.statusCode, "Hotel offer request failed: \(errorMessage)")
        }
        
        struct SingleHotelOfferResponse: Codable {
            let data: HotelOffers
        }
        
        let singleHotelOfferResponse = try JSONDecoder().decode(SingleHotelOfferResponse.self, from: data)
        print("✅ Successfully retrieved hotel offer: \(singleHotelOfferResponse.data.hotel.name)")
        return singleHotelOfferResponse.data
    }
}

