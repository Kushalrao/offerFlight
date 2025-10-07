//
//  FlightDateModels.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import Foundation

// MARK: - Flight Offers Response Models (v2 API)

struct FlightOffersResponse: Codable {
    let data: [FlightOffer]
    let dictionaries: Dictionaries
    let meta: CollectionMeta
    let warnings: [Warning]?
}

struct FlightOffer: Codable, Identifiable {
    let id: String
    let type: String
    let source: String
    let instantTicketingRequired: Bool
    let nonHomogeneous: Bool
    let oneWay: Bool
    let lastTicketingDate: String
    let lastTicketingDateTime: String?
    let numberOfBookableSeats: Int
    let itineraries: [Itinerary]
    let price: ExtendedPrice
    let pricingOptions: PricingOptions
    let validatingAirlineCodes: [String]
    let travelerPricings: [TravelerPricing]
}

struct Itinerary: Codable {
    let duration: String
    let segments: [Segment]
}

struct Segment: Codable {
    let departure: FlightEndPoint
    let arrival: FlightEndPoint
    let carrierCode: String
    let number: String
    let aircraft: AircraftEquipment
    let operating: OperatingFlight?
    let duration: String
    let id: String
    let numberOfStops: Int
    let blacklistedInEU: Bool
    let co2Emissions: [Co2Emission]?
}

struct FlightEndPoint: Codable {
    let iataCode: String
    let terminal: String?
    let at: String
}

struct AircraftEquipment: Codable {
    let code: String
}

struct OperatingFlight: Codable {
    let carrierCode: String
}

struct Co2Emission: Codable {
    let weight: Int
    let weightUnit: String
    let cabin: String
}

struct ExtendedPrice: Codable {
    let currency: String
    let total: String
    let base: String
    let fees: [Fee]?
    let taxes: [Tax]?
    let refundableTaxes: String?
    let grandTotal: String?
    let billingCurrency: String?
    let margin: String?
    
    var formattedPrice: String {
        return "\(currency) \(total)"
    }
}

struct Fee: Codable {
    let amount: String
    let type: String
}

struct Tax: Codable {
    let amount: String
    let code: String
}

struct Price: Codable {
    let currency: String
    let total: String
    let base: String
    let fees: [Fee]?
    let taxes: [Tax]?
    let refundableTaxes: String?
}

struct PricingOptions: Codable {
    let fareType: [String]?
    let includedCheckedBagsOnly: Bool?
    let refundableFare: Bool?
    let noRestrictionFare: Bool?
    let noPenaltyFare: Bool?
}

struct TravelerPricing: Codable {
    let travelerId: String
    let fareOption: String
    let travelerType: String
    let associatedAdultId: String?
    let price: Price
    let fareDetailsBySegment: [FareDetailsBySegment]
}

struct FareDetailsBySegment: Codable {
    let segmentId: String
    let cabin: String?
    let fareBasis: String?
    let brandedFare: String?
    let `class`: String?
    let isAllotment: Bool?
    let includedCheckedBags: BaggageAllowance?
    let additionalServices: AdditionalServices?
}

struct BaggageAllowance: Codable {
    let quantity: Int?
    let weight: Int?
    let weightUnit: String?
}

struct AdditionalServices: Codable {
    let chargeableCheckedBags: ChargeableCheckedBags?
    let chargeableSeat: ChargeableSeat?
    let otherServices: [String]?
}

struct ChargeableCheckedBags: Codable {
    let id: String
    let quantity: Int?
    let weight: Int?
    let weightUnit: String?
}

struct ChargeableSeat: Codable {
    let id: String
    let number: String?
}

struct Dictionaries: Codable {
    let locations: [String: LocationValue]
    let aircraft: [String: String]?
    let currencies: [String: String]?
    let carriers: [String: String]?
}

struct LocationValue: Codable {
    let cityCode: String?
    let countryCode: String?
}

struct CollectionMeta: Codable {
    let count: Int
    let oneWayCombinations: [OneWayCombination]?
    let links: CollectionLinks?
}

struct OneWayCombination: Codable {
    let originDestinationId: String
    let flightOfferIds: [String]
}

struct CollectionLinks: Codable {
    let `self`: String?
    let next: String?
    let previous: String?
    let last: String?
    let first: String?
    let up: String?
}

struct Warning: Codable {
    let status: Int
    let code: Int
    let title: String
    let detail: String?
    let source: WarningSource?
}

struct WarningSource: Codable {
    let parameter: String?
    let pointer: String?
    let example: String?
}

// MARK: - Search Parameters Model

struct FlightSearchParameters {
    var origin: String = ""
    var destination: String = ""
    var departureDate: String = ""
    var returnDate: String = ""
    var oneWay: Bool = false
    var adults: Int = 1
    var children: Int = 0
    var infants: Int = 0
    var travelClass: String = ""
    var nonStop: Bool = false
    var maxPrice: Int?
    var max: Int = 10
    var currencyCode: String = "USD" // Default to USD
    
    var isValid: Bool {
        return !origin.isEmpty && !destination.isEmpty && !departureDate.isEmpty
    }
    
    var queryParameters: [URLQueryItem] {
        var params: [URLQueryItem] = []
        
        // Required parameters
        params.append(URLQueryItem(name: "originLocationCode", value: origin))
        params.append(URLQueryItem(name: "destinationLocationCode", value: destination))
        params.append(URLQueryItem(name: "departureDate", value: departureDate))
        params.append(URLQueryItem(name: "adults", value: String(adults)))
        
        // Optional parameters
        if !returnDate.isEmpty {
            params.append(URLQueryItem(name: "returnDate", value: returnDate))
        }
        
        if children > 0 {
            params.append(URLQueryItem(name: "children", value: String(children)))
        }
        
        if infants > 0 {
            params.append(URLQueryItem(name: "infants", value: String(infants)))
        }
        
        if !travelClass.isEmpty {
            params.append(URLQueryItem(name: "travelClass", value: travelClass))
        }
        
        if nonStop {
            params.append(URLQueryItem(name: "nonStop", value: "true"))
        }
        
        if let maxPrice = maxPrice {
            params.append(URLQueryItem(name: "maxPrice", value: String(maxPrice)))
        }
        
        // Add currency code
        params.append(URLQueryItem(name: "currencyCode", value: currencyCode))
        
        params.append(URLQueryItem(name: "max", value: String(max)))
        
        return params
    }
}

// MARK: - Error Models

enum FlightAPIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    case serverError(Int, String)
    case noResults
    case invalidParameters
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error \(code): \(message)"
        case .noResults:
            return "No flights found for the given criteria"
        case .invalidParameters:
            return "Invalid search parameters"
        }
    }
}