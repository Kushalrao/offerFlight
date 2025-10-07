//
//  ActivityAPIService.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation
import Combine

class ActivityAPIService: ObservableObject {
    static let shared = ActivityAPIService()
    
    private let baseURL = "https://test.api.amadeus.com/v1"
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
            print("✅ Using cached token for activities")
            return token
        }
        
        print("🔐 Requesting new authentication token for activities...")
        
        // Request new token
        guard let url = URL(string: "https://test.api.amadeus.com/v1/security/oauth2/token") else {
            throw ActivityAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "grant_type=client_credentials&client_id=\(apiKey)&client_secret=\(apiSecret)"
        request.httpBody = body.data(using: .utf8)
        
        print("🔐 Auth URL: \(url)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ActivityAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🔐 Auth Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication failed"
            throw ActivityAPIError.serverError(httpResponse.statusCode, "Authentication failed: \(errorMessage)")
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
        
        print("✅ Authentication successful for activities, token expires in \(tokenResponse.expires_in) seconds")
        return tokenResponse.access_token
    }
    
    // MARK: - Activities Search
    
    func searchActivities(parameters: ActivitySearchParameters) async throws -> ActivitiesResponse {
        let token = try await authenticate()
        
        guard let url = URL(string: "\(baseURL)/shopping/activities") else {
            throw ActivityAPIError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = parameters.queryParameters
        
        guard let finalURL = components?.url else {
            throw ActivityAPIError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        // Debug: Print the request URL
        print("🎯 Activities API Request URL: \(finalURL)")
        print("🎯 Query Parameters: \(parameters.queryParameters)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ActivityAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        // Debug: Print response details
        print("🎯 HTTP Status Code: \(httpResponse.statusCode)")
        print("🎯 Response Data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        switch httpResponse.statusCode {
        case 200:
            break
        case 400:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Invalid parameters"
            print("❌ 400 Error: \(errorMessage)")
            throw ActivityAPIError.serverError(400, "Invalid parameters: \(errorMessage)")
        case 404:
            let errorMessage = String(data: data, encoding: .utf8) ?? "No results"
            print("❌ 404 Error: \(errorMessage)")
            throw ActivityAPIError.noResults
        case 500:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Server error"
            print("❌ 500 Error: \(errorMessage)")
            throw ActivityAPIError.serverError(500, "Server error: \(errorMessage)")
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ \(httpResponse.statusCode) Error: \(errorMessage)")
            throw ActivityAPIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
        
        do {
            let activitiesResponse = try JSONDecoder().decode(ActivitiesResponse.self, from: data)
            print("✅ Successfully decoded activities response with \(activitiesResponse.data.count) results")
            return activitiesResponse
        } catch {
            print("❌ Decoding error: \(error)")
            print("❌ Response data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            
            // Try to decode as a more flexible structure to see what we're getting
            if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) {
                print("❌ Raw JSON structure: \(jsonObject)")
            }
            
            throw ActivityAPIError.decodingError
        }
    }
    
    // MARK: - Get Single Activity
    
    func getActivity(activityId: String) async throws -> Activity {
        let token = try await authenticate()
        
        guard let url = URL(string: "\(baseURL)/shopping/activities/\(activityId)") else {
            throw ActivityAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.amadeus+json", forHTTPHeaderField: "Accept")
        
        print("🎯 Get Activity URL: \(url)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ActivityAPIError.networkError(NSError(domain: "Invalid response", code: 0))
        }
        
        print("🎯 Get Activity Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Activity not found"
            throw ActivityAPIError.serverError(httpResponse.statusCode, "Activity request failed: \(errorMessage)")
        }
        
        struct SingleActivityResponse: Codable {
            let data: Activity
            let meta: ActivityMeta
            let warnings: [ActivityWarning]?
        }
        
        let singleActivityResponse = try JSONDecoder().decode(SingleActivityResponse.self, from: data)
        print("✅ Successfully retrieved activity: \(singleActivityResponse.data.name)")
        return singleActivityResponse.data
    }
}
