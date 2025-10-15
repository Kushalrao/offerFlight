//
//  HotelModels.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation

// MARK: - Hotel Search Response Models

struct HotelSearchResponse: Codable {
    let data: [HotelOffers]
}

struct HotelOffers: Codable, Identifiable {
    let id = UUID()
    let type: String
    let available: Bool
    let selfLink: String?
    let offers: [HotelOffer]
    let hotel: Hotel
    
    enum CodingKeys: String, CodingKey {
        case type, available, offers, hotel
        case selfLink = "self"
    }
}

struct Hotel: Codable {
    let type: String
    let hotelId: String
    let chainCode: String?
    let brandCode: String?
    let dupeId: String?
    let name: String
    let cityCode: String
    let latitude: Double?
    let longitude: Double?
    let address: HotelAddress?
    let amenities: [String]?
}

struct HotelAddress: Codable {
    let countryCode: String?
    let cityName: String?
    let street: String?
    let postalCode: String?
}

struct HotelOffer: Codable, Identifiable {
    let id: String
    let checkInDate: String
    let checkOutDate: String
    let rateCode: String
    let rateFamilyEstimated: RateFamily?
    let category: String?
    let description: QualifiedText?
    let room: RoomDetails
    let guests: Guests
    let price: HotelPrice
    let policies: PolicyDetails?
    let selfLink: String?
    
    enum CodingKeys: String, CodingKey {
        case id, checkInDate, checkOutDate, rateCode, rateFamilyEstimated, category, description, room, guests, price, policies
        case selfLink = "self"
    }
}

struct RateFamily: Codable {
    let code: String
    let type: String
}

struct QualifiedText: Codable {
    let text: String
    let lang: String?
}

struct RoomDetails: Codable {
    let type: String
    let typeEstimated: RoomTypeEstimated?
    let description: QualifiedText?
}

struct RoomTypeEstimated: Codable {
    let category: String?
    let beds: Int?
    let bedType: String?
}

struct Guests: Codable {
    let adults: Int
    let childAges: [Int]?
}

struct HotelPrice: Codable {
    let currency: String
    let base: String
    let total: String
    let sellingTotal: String?
    let taxes: [Tax]?
    let markups: [Markup]?
    let variations: PriceVariations?
    
    var formattedPrice: String {
        return "\(currency) \(total)"
    }
}

struct Tax: Codable {
    let amount: String
    let currency: String
    let code: String?
    let percentage: String?
    let included: Bool?
    let description: String?
    let pricingFrequency: String?
    let pricingMode: String?
}

struct Markup: Codable {
    let amount: String
}

struct PriceVariations: Codable {
    let average: PriceVariation?
    let changes: [PriceVariation]?
}

struct Price: Codable {
    let currency: String
    let sellingTotal: String?
    let total: String?
    let base: String?
    let markups: [Markup]?
}

struct PriceVariation: Codable {
    let startDate: String
    let endDate: String
    let currency: String?
    let sellingTotal: String?
    let total: String?
    let base: String?
    let markups: [Markup]?
}

struct PolicyDetails: Codable {
    let paymentType: String?
    let guarantee: GuaranteePolicy?
    let deposit: DepositPolicy?
    let prepay: DepositPolicy?
    let holdTime: HoldPolicy?
    let cancellations: [CancellationPolicy]?
    let checkInOut: CheckInOutPolicy?
}

struct GuaranteePolicy: Codable {
    let description: QualifiedText?
    let acceptedPayments: PaymentPolicy?
}

struct DepositPolicy: Codable {
    let amount: String?
    let deadline: String?
    let description: QualifiedText?
    let acceptedPayments: PaymentPolicy?
}

struct HoldPolicy: Codable {
    let deadline: String
}

struct CancellationPolicy: Codable {
    let type: String?
    let amount: String?
    let numberOfNights: Int?
    let percentage: String?
    let deadline: String?
    let description: QualifiedText?
}

struct CheckInOutPolicy: Codable {
    let checkIn: String?
    let checkInDescription: QualifiedText?
    let checkOut: String?
    let checkOutDescription: QualifiedText?
}

struct PaymentPolicy: Codable {
    let creditCards: [String]?
    let methods: [String]?
}

// MARK: - Hotel Search Parameters

struct HotelSearchParameters {
    var hotelIds: [String] = []
    var adults: Int = 1
    var checkInDate: String = ""
    var checkOutDate: String = ""
    var countryOfResidence: String = ""
    var roomQuantity: Int = 1
    var priceRange: String = ""
    var currency: String = "USD"
    var paymentPolicy: String = "NONE"
    var boardType: String = ""
    var includeClosed: Bool = false
    var bestRateOnly: Bool = true
    var lang: String = "EN"
    
    var isValid: Bool {
        return !hotelIds.isEmpty && !checkInDate.isEmpty
    }
    
    var queryParameters: [URLQueryItem] {
        var params: [URLQueryItem] = []
        
        // Required parameters
        for hotelId in hotelIds {
            params.append(URLQueryItem(name: "hotelIds", value: hotelId))
        }
        
        params.append(URLQueryItem(name: "adults", value: String(adults)))
        
        if !checkInDate.isEmpty {
            params.append(URLQueryItem(name: "checkInDate", value: checkInDate))
        }
        
        if !checkOutDate.isEmpty {
            params.append(URLQueryItem(name: "checkOutDate", value: checkOutDate))
        }
        
        if !countryOfResidence.isEmpty {
            params.append(URLQueryItem(name: "countryOfResidence", value: countryOfResidence))
        }
        
        params.append(URLQueryItem(name: "roomQuantity", value: String(roomQuantity)))
        
        if !priceRange.isEmpty {
            params.append(URLQueryItem(name: "priceRange", value: priceRange))
        }
        
        params.append(URLQueryItem(name: "currency", value: currency))
        
        if !paymentPolicy.isEmpty {
            params.append(URLQueryItem(name: "paymentPolicy", value: paymentPolicy))
        }
        
        if !boardType.isEmpty {
            params.append(URLQueryItem(name: "boardType", value: boardType))
        }
        
        params.append(URLQueryItem(name: "includeClosed", value: String(includeClosed)))
        params.append(URLQueryItem(name: "bestRateOnly", value: String(bestRateOnly)))
        params.append(URLQueryItem(name: "lang", value: lang))
        
        return params
    }
}

// MARK: - Popular Hotels for Demo

extension HotelSearchParameters {
    static let popularHotels: [String: String] = [
        "MCLONGHM": "JW Marriott Grosvenor House London",
        "ADPAR001": "Hotel de Paris",
        "RTNYC001": "Ritz-Carlton New York",
        "MCMAD001": "Marriott Madrid",
        "ADROM001": "Hotel Roma",
        "RTBER001": "Ritz-Carlton Berlin",
        "MCPAR001": "Marriott Paris",
        "ADLON001": "Hotel London",
        "RTMAD001": "Ritz-Carlton Madrid",
        "MCROM001": "Marriott Rome"
    ]
}

// MARK: - Error Models for Hotels

enum HotelAPIError: Error, LocalizedError {
    case invalidURL
    case decodingError
    case networkError(Error)
    case serverError(Int, String)
    case noResults
    case invalidHotelIds
    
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
            return "No hotels found for the given criteria."
        case .invalidHotelIds:
            return "Please provide valid hotel IDs."
        }
    }
}
