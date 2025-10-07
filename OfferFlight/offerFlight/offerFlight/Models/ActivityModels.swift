//
//  ActivityModels.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation

// MARK: - Tours and Activities Response Models

struct ActivitiesResponse: Codable {
    let data: [Activity]
    let meta: ActivityMeta
    let warnings: [ActivityWarning]?
}

struct Activity: Codable, Identifiable {
    let id: String
    let type: String
    let selfLink: ActivityLink
    let name: String
    let shortDescription: String?
    let description: String?
    let geoCode: ActivityGeoCode
    let rating: String?
    let price: ActivityPrice?
    let pictures: [String]?
    let bookingLink: String?
    let minimumDuration: String?
    
    enum CodingKeys: String, CodingKey {
        case id, type, name, shortDescription, description, geoCode, rating, price, pictures, bookingLink, minimumDuration
        case selfLink = "self"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        type = try container.decode(String.self, forKey: .type)
        selfLink = try container.decode(ActivityLink.self, forKey: .selfLink)
        name = try container.decode(String.self, forKey: .name)
        shortDescription = try container.decodeIfPresent(String.self, forKey: .shortDescription)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        geoCode = try container.decode(ActivityGeoCode.self, forKey: .geoCode)
        rating = try container.decodeIfPresent(String.self, forKey: .rating)
        price = try container.decodeIfPresent(ActivityPrice.self, forKey: .price)
        pictures = try container.decodeIfPresent([String].self, forKey: .pictures)
        bookingLink = try container.decodeIfPresent(String.self, forKey: .bookingLink)
        minimumDuration = try container.decodeIfPresent(String.self, forKey: .minimumDuration)
    }
}

struct ActivityLink: Codable {
    let href: String
    let methods: [String]
}

struct ActivityGeoCode: Codable {
    let latitude: Double
    let longitude: Double
}

struct ActivityPrice: Codable {
    let amount: String
    let currencyCode: String
    
    var formattedPrice: String {
        return "\(currencyCode) \(amount)"
    }
}

struct ActivityMeta: Codable {
    let count: Int
    let links: ActivityMetaLinks?
}

struct ActivityMetaLinks: Codable {
    let `self`: String?
    let next: String?
    let previous: String?
    let last: String?
    let first: String?
    let up: String?
}

struct ActivityWarning: Codable {
    let status: Int
    let code: Int
    let title: String
    let detail: String?
    let source: ActivityWarningSource?
}

struct ActivityWarningSource: Codable {
    let parameter: String?
    let pointer: String?
    let example: String?
}

// MARK: - Activity Search Parameters

struct ActivitySearchParameters {
    var latitude: Double = 0.0
    var longitude: Double = 0.0
    var radius: Int = 1 // Default 1km radius
    
    var isValid: Bool {
        return latitude != 0.0 && longitude != 0.0
    }
    
    var queryParameters: [URLQueryItem] {
        var params: [URLQueryItem] = []
        
        params.append(URLQueryItem(name: "latitude", value: String(latitude)))
        params.append(URLQueryItem(name: "longitude", value: String(longitude)))
        params.append(URLQueryItem(name: "radius", value: String(radius)))
        
        return params
    }
}

// MARK: - Popular Cities for Activities

extension ActivitySearchParameters {
    static let popularCities: [String: (lat: Double, lon: Double)] = [
        "Madrid": (40.4168, -3.7038),
        "Barcelona": (41.3851, 2.1734),
        "Paris": (48.8566, 2.3522),
        "London": (51.5074, -0.1278),
        "Rome": (41.9028, 12.4964),
        "Amsterdam": (52.3676, 4.9041),
        "Berlin": (52.5200, 13.4050),
        "Vienna": (48.2082, 16.3738),
        "Prague": (50.0755, 14.4378),
        "Florence": (43.7696, 11.2558),
        "Venice": (45.4408, 12.3155),
        "Lisbon": (38.7223, -9.1393),
        "Porto": (41.1579, -8.6291),
        "Seville": (37.3891, -5.9845),
        "Valencia": (39.4699, -0.3763)
    ]
}

// MARK: - Error Models for Activities

enum ActivityAPIError: Error, LocalizedError {
    case invalidURL
    case decodingError
    case networkError(Error)
    case serverError(Int, String)
    case noResults
    case invalidCoordinates
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL for the API request is invalid."
        case .decodingError:
            return "Failed to decode the API response."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let statusCode, let message):
            return "Server error \(statusCode): \(message)"
        case .noResults:
            return "No activities found for the given location."
        case .invalidCoordinates:
            return "Please provide valid latitude and longitude coordinates."
        }
    }
}
