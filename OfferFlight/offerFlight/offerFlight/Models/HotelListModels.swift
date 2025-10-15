//
//  HotelListModels.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import Foundation

// MARK: - Hotel List Response Models (v1 API)

struct HotelListResponse: Codable {
    let data: [HotelListData]
    let meta: HotelListMeta?
}

struct HotelListData: Codable, Identifiable {
    let type: String?
    let hotelId: String
    let chainCode: String?
    let dupeId: Int?
    let name: String
    let cityCode: String?
    let iataCode: String?
    let latitude: Double?
    let longitude: Double?
    let address: HotelListAddress?
    let contact: HotelListContact?
    let amenities: [String]?
    let media: [HotelListMedia]?
    let distance: HotelListDistance?
    let lastUpdate: String?
    
    var id: String { hotelId }
}

struct HotelListAddress: Codable {
    let lines: [String]?
    let postalCode: String?
    let cityName: String?
    let countryCode: String?
    let stateCode: String?
}

struct HotelListContact: Codable {
    let phone: String?
    let fax: String?
    let email: String?
}

struct HotelListMedia: Codable {
    let uri: String?
    let category: String?
}

struct HotelListDistance: Codable {
    let value: Double?
    let unit: String?
}

struct HotelListMeta: Codable {
    let count: Int?
    let links: HotelListMetaLinks?
}

struct HotelListMetaLinks: Codable {
    let `self`: String?
}

// MARK: - Hotel List Search Parameters

struct HotelListSearchParameters {
    var cityCode: String = ""
    var latitude: Double?
    var longitude: Double?
    var radius: Int? // in KM or MILE
    var radiusUnit: String? // MILE or KM
    var chains: String? // comma separated list of chain codes
    var amenities: String? // comma separated list of amenity codes
    var ratings: String? // comma separated list of star ratings (1-5)
    var hotelName: String?
    var hotelSource: String = "ALL" // ALL or BEDBANK or DIRECTCHAIN
    
    var isValid: Bool {
        return !cityCode.isEmpty || (latitude != nil && longitude != nil)
    }
    
    var queryParameters: [URLQueryItem] {
        var params: [URLQueryItem] = []
        
        if !cityCode.isEmpty {
            params.append(URLQueryItem(name: "cityCode", value: cityCode))
        }
        if let lat = latitude {
            params.append(URLQueryItem(name: "latitude", value: String(lat)))
        }
        if let lon = longitude {
            params.append(URLQueryItem(name: "longitude", value: String(lon)))
        }
        if let rad = radius {
            params.append(URLQueryItem(name: "radius", value: String(rad)))
        }
        if let unit = radiusUnit {
            params.append(URLQueryItem(name: "radiusUnit", value: unit))
        }
        if let ch = chains {
            params.append(URLQueryItem(name: "chains", value: ch))
        }
        if let am = amenities {
            params.append(URLQueryItem(name: "amenities", value: am))
        }
        if let rt = ratings {
            params.append(URLQueryItem(name: "ratings", value: rt))
        }
        if let name = hotelName {
            params.append(URLQueryItem(name: "hotelName", value: name))
        }
        params.append(URLQueryItem(name: "hotelSource", value: hotelSource))
        
        return params
    }
}

// MARK: - Popular Cities for Hotel Search

extension HotelListSearchParameters {
    static let popularCities: [(name: String, code: String)] = [
        ("London", "LON"),
        ("New York", "NYC"),
        ("Paris", "PAR"),
        ("Tokyo", "TYO"),
        ("Los Angeles", "LAX"),
        ("Dubai", "DXB"),
        ("Singapore", "SIN"),
        ("Barcelona", "BCN"),
        ("Rome", "ROM"),
        ("Madrid", "MAD"),
        ("Berlin", "BER"),
        ("Amsterdam", "AMS"),
        ("Sydney", "SYD"),
        ("Hong Kong", "HKG"),
        ("Bangkok", "BKK"),
        ("Mumbai", "BOM"),
        ("Delhi", "DEL")
    ]
}
