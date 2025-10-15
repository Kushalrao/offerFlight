//
//  FlightTrackingModels.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation
import CoreLocation

// MARK: - Flight Track Request

struct FlightTrackRequest {
    var flightNumber: String = ""
    var date: Date = Date()
    
    var isValid: Bool {
        return !flightNumber.isEmpty
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

// MARK: - FlightAware API Response Models

struct FlightAwareResponse: Codable {
    let flights: [TrackedFlight]?
}

struct TrackedFlight: Codable, Identifiable {
    let faFlightId: String?
    let ident: String?
    let identIcao: String?
    let identIata: String?
    let actualOff: String?
    let actualOn: String?
    let origin: Airport?
    let destination: Airport?
    let lastPosition: FlightPosition?
    let aircraftType: String?
    let operatorIcao: String?
    let operatorIata: String?
    let flightOperator: String?
    let registration: String?
    let status: String?
    let scheduledOff: String?
    let scheduledOn: String?
    let estimatedOff: String?
    let estimatedOn: String?
    let progressPercent: Int?
    let baggage: String?
    let gateOrigin: String?
    let gateDestination: String?
    let terminalOrigin: String?
    let terminalDestination: String?
    
    var id: String {
        return faFlightId ?? ident ?? UUID().uuidString
    }
    
    enum CodingKeys: String, CodingKey {
        case faFlightId = "fa_flight_id"
        case ident, identIcao = "ident_icao", identIata = "ident_iata"
        case actualOff = "actual_off", actualOn = "actual_on"
        case origin, destination
        case lastPosition = "last_position"
        case aircraftType = "aircraft_type"
        case operatorIcao = "operator_icao"
        case operatorIata = "operator_iata"
        case flightOperator = "operator", registration, status
        case scheduledOff = "scheduled_off"
        case scheduledOn = "scheduled_on"
        case estimatedOff = "estimated_off"
        case estimatedOn = "estimated_on"
        case progressPercent = "progress_percent"
        case baggage
        case gateOrigin = "gate_origin"
        case gateDestination = "gate_destination"
        case terminalOrigin = "terminal_origin"
        case terminalDestination = "terminal_destination"
    }
}

struct Airport: Codable {
    let code: String?
    let codeIcao: String?
    let codeIata: String?
    let codeLid: String?
    let timezone: String?
    let name: String?
    let city: String?
    let airportInfoUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case code, codeIcao = "code_icao", codeIata = "code_iata", codeLid = "code_lid"
        case timezone, name, city
        case airportInfoUrl = "airport_info_url"
    }
}

struct FlightPosition: Codable {
    let faFlightId: String?
    let altitude: Int?
    let altitudeChange: String?
    let groundspeed: Int?
    let heading: Int?
    let latitude: Double?
    let longitude: Double?
    let timestamp: String?
    let updateType: String?
    
    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
    
    var formattedAltitude: String {
        guard let alt = altitude else { return "N/A" }
        return "\(alt) ft"
    }
    
    var formattedSpeed: String {
        guard let speed = groundspeed else { return "N/A" }
        return "\(speed) kts"
    }
    
    var formattedHeading: String {
        guard let hdg = heading else { return "N/A" }
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((Double(hdg) + 22.5) / 45.0) % 8
        return "\(hdg)° \(directions[index])"
    }
    
    enum CodingKeys: String, CodingKey {
        case faFlightId = "fa_flight_id"
        case altitude, altitudeChange = "altitude_change"
        case groundspeed, heading, latitude, longitude, timestamp
        case updateType = "update_type"
    }
}

// MARK: - Flight Track Response (for path)

struct FlightTrackResponse: Codable {
    let positions: [FlightPosition]?
}

// MARK: - Flight Status Enum

enum FlightStatus: String {
    case scheduled = "Scheduled"
    case filed = "Filed"
    case active = "Active"
    case enroute = "En Route"
    case landed = "Landed"
    case cancelled = "Cancelled"
    case diverted = "Diverted"
    case unknown = "Unknown"
    
    var color: String {
        switch self {
        case .scheduled, .filed:
            return "blue"
        case .active, .enroute:
            return "green"
        case .landed:
            return "gray"
        case .cancelled:
            return "red"
        case .diverted:
            return "orange"
        case .unknown:
            return "secondary"
        }
    }
    
    static func from(_ status: String?) -> FlightStatus {
        guard let status = status?.lowercased() else { return .unknown }
        
        if status.contains("scheduled") { return .scheduled }
        if status.contains("filed") { return .filed }
        if status.contains("active") || status.contains("enroute") || status.contains("en route") { return .enroute }
        if status.contains("landed") || status.contains("arrived") { return .landed }
        if status.contains("cancelled") || status.contains("canceled") { return .cancelled }
        if status.contains("diverted") { return .diverted }
        
        return .unknown
    }
}

// MARK: - Flight Tracking State

struct FlightTrackingState {
    var isSearching: Bool = false
    var hasSearched: Bool = false
    var trackedFlight: TrackedFlight?
    var flightTrack: [FlightPosition] = []
    var errorMessage: String?
    var isLoadingTrack: Bool = false
}

