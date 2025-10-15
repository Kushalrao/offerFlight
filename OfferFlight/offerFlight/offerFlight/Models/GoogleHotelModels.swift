//
//  GoogleHotelModels.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation

// MARK: - Google Hotels Response Models

struct GoogleHotelsResponse: Codable {
    let properties: [GoogleHotelProperty]?
}

struct GoogleHotelProperty: Codable, Identifiable {
    let type: String?
    let propertyToken: String?
    let dataId: String?
    let name: String
    let link: String?
    let description: String?
    let gpsCoordinates: GPSCoordinates?
    let city: String?
    let country: String?
    let checkInTime: String?
    let checkOutTime: String?
    let pricePerNight: PriceInfo?
    let totalPrice: PriceInfo?
    let nearbyPlaces: [NearbyPlace]?
    let hotelClass: String?
    let extractedHotelClass: Int?
    let rating: Double?
    let reviews: Int?
    let reviewsHistogram: ReviewsHistogram?
    let locationRating: Double?
    let proximityToThingsToDoRating: Double?
    let proximityToTransitRating: Double?
    let airportAccessRating: Double?
    let reviewsBreakdown: [ReviewBreakdown]?
    let amenities: [String]?
    let excludedAmenities: [String]?
    let essentialInfo: [String]?
    let images: [HotelImage]?
    
    var id: String {
        propertyToken ?? dataId ?? name
    }
    
    enum CodingKeys: String, CodingKey {
        case type
        case propertyToken = "property_token"
        case dataId = "data_id"
        case name, link, description
        case gpsCoordinates = "gps_coordinates"
        case city, country
        case checkInTime = "check_in_time"
        case checkOutTime = "check_out_time"
        case pricePerNight = "price_per_night"
        case totalPrice = "total_price"
        case nearbyPlaces = "nearby_places"
        case hotelClass = "hotel_class"
        case extractedHotelClass = "extracted_hotel_class"
        case rating, reviews
        case reviewsHistogram = "reviews_histogram"
        case locationRating = "location_rating"
        case proximityToThingsToDoRating = "proximity_to_things_to_do_rating"
        case proximityToTransitRating = "proximity_to_transit_rating"
        case airportAccessRating = "airport_access_rating"
        case reviewsBreakdown = "reviews_breakdown"
        case amenities
        case excludedAmenities = "excluded_amenities"
        case essentialInfo = "essential_info"
        case images
    }
}

struct GPSCoordinates: Codable {
    let latitude: Double
    let longitude: Double
}

struct PriceInfo: Codable {
    let price: String?
    let extractedPrice: Double?
    let priceBeforeTaxes: String?
    let extractedPriceBeforeTaxes: Double?
    
    var formattedPrice: String {
        if let price = price {
            return price
        } else if let extracted = extractedPrice {
            return String(format: "$%.0f", extracted)
        }
        return "N/A"
    }
    
    enum CodingKeys: String, CodingKey {
        case price
        case extractedPrice = "extracted_price"
        case priceBeforeTaxes = "price_before_taxes"
        case extractedPriceBeforeTaxes = "extracted_price_before_taxes"
    }
}

struct NearbyPlace: Codable {
    let name: String
    let transportations: [Transportation]?
}

struct Transportation: Codable {
    let type: String?
    let duration: String
}

struct ReviewsHistogram: Codable {
    let one: Int?
    let two: Int?
    let three: Int?
    let four: Int?
    let five: Int?
    
    enum CodingKeys: String, CodingKey {
        case one = "1"
        case two = "2"
        case three = "3"
        case four = "4"
        case five = "5"
    }
}

struct ReviewBreakdown: Codable {
    let name: String
    let description: String?
    let total: Int
    let positive: Int
    let neutral: Int
    let negative: Int
}

struct HotelImage: Codable {
    let thumbnail: String?
    let original: String?
}

// MARK: - Search Parameters

struct GoogleHotelSearchParameters {
    var query: String = ""
    var checkInDate: String = ""
    var checkOutDate: String = ""
    var adults: Int = 2
    var children: Int = 0
    var currency: String = "USD"
    var gl: String = "us"
    var hl: String = "en"
    var propertyType: String? // "hotel" or "vacation_rental"
    var sortBy: String? // "relevance", "lowest_price", "highest_rating", "most_reviewed"
    var priceMin: Int?
    var priceMax: Int?
    var rating: Int? // 7, 8, 9
    var freeCancellation: Bool = false
    var hotelClass: Int? // 1-5
    
    var isValid: Bool {
        return !query.isEmpty && !checkInDate.isEmpty && !checkOutDate.isEmpty
    }
    
    func toQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        items.append(URLQueryItem(name: "engine", value: "google_hotels"))
        items.append(URLQueryItem(name: "q", value: query))
        items.append(URLQueryItem(name: "check_in_date", value: checkInDate))
        items.append(URLQueryItem(name: "check_out_date", value: checkOutDate))
        items.append(URLQueryItem(name: "adults", value: String(adults)))
        
        if children > 0 {
            items.append(URLQueryItem(name: "children", value: String(children)))
        }
        
        items.append(URLQueryItem(name: "currency", value: currency))
        items.append(URLQueryItem(name: "gl", value: gl))
        items.append(URLQueryItem(name: "hl", value: hl))
        
        if let propertyType = propertyType {
            items.append(URLQueryItem(name: "property_type", value: propertyType))
        }
        
        if let sortBy = sortBy {
            items.append(URLQueryItem(name: "sort_by", value: sortBy))
        }
        
        if let priceMin = priceMin {
            items.append(URLQueryItem(name: "price_min", value: String(priceMin)))
        }
        
        if let priceMax = priceMax {
            items.append(URLQueryItem(name: "price_max", value: String(priceMax)))
        }
        
        if let rating = rating {
            items.append(URLQueryItem(name: "rating", value: String(rating)))
        }
        
        if freeCancellation {
            items.append(URLQueryItem(name: "free_cancellation", value: "true"))
        }
        
        if let hotelClass = hotelClass {
            items.append(URLQueryItem(name: "hotel_class", value: String(hotelClass)))
        }
        
        return items
    }
}

// MARK: - Popular Cities

extension GoogleHotelSearchParameters {
    static let popularCities: [(name: String, query: String)] = [
        ("London", "Hotels in London"),
        ("New York", "Hotels in New York"),
        ("Paris", "Hotels in Paris"),
        ("Tokyo", "Hotels in Tokyo"),
        ("Los Angeles", "Hotels in Los Angeles"),
        ("Dubai", "Hotels in Dubai"),
        ("Singapore", "Hotels in Singapore"),
        ("Barcelona", "Hotels in Barcelona"),
        ("Rome", "Hotels in Rome"),
        ("Madrid", "Hotels in Madrid"),
        ("Berlin", "Hotels in Berlin"),
        ("Amsterdam", "Hotels in Amsterdam"),
        ("Sydney", "Hotels in Sydney"),
        ("Hong Kong", "Hotels in Hong Kong"),
        ("Bangkok", "Hotels in Bangkok"),
        ("Mumbai", "Hotels in Mumbai"),
        ("Delhi", "Hotels in Delhi")
    ]
}

// MARK: - API Error

enum GoogleHotelAPIError: Error, LocalizedError {
    case invalidURL
    case decodingError
    case networkError(Error)
    case serverError(Int, String)
    case noResults
    case invalidAPIKey
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .decodingError:
            return "Failed to decode response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error \(code): \(message)"
        case .noResults:
            return "No hotels found"
        case .invalidAPIKey:
            return "Invalid API key. Please check your SearchAPI configuration."
        }
    }
}

