//
//  WeatherModels.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation

// MARK: - Weather API Response Models

struct WeatherResponse: Codable {
    let latitude: Double
    let longitude: Double
    let timezone: String
    let daily: DailyWeatherData
}

struct DailyWeatherData: Codable {
    let time: [String]
    let weatherCode: [Int]
    let temperatureMax: [Double]
    let temperatureMin: [Double]
    
    enum CodingKeys: String, CodingKey {
        case time
        case weatherCode = "weather_code"
        case temperatureMax = "temperature_2m_max"
        case temperatureMin = "temperature_2m_min"
    }
}

// MARK: - Parsed Weather Models

struct DailyWeather: Identifiable {
    let id = UUID()
    let date: String
    let temperatureMax: Double
    let temperatureMin: Double
    let weatherCode: Int
    
    var condition: WeatherCondition {
        WeatherCondition.from(code: weatherCode)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: date) {
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
        return date
    }
    
    var temperatureRange: String {
        return "\(Int(temperatureMin))° - \(Int(temperatureMax))°"
    }
}

// MARK: - Weather Conditions

enum WeatherCondition: String {
    case sunny = "Sunny"
    case partlyCloudy = "Partly Cloudy"
    case cloudy = "Cloudy"
    case overcast = "Overcast"
    case foggy = "Foggy"
    case drizzle = "Drizzle"
    case rainy = "Rainy"
    case snowy = "Snowy"
    case thunderstorm = "Thunderstorm"
    case unknown = "Unknown"
    
    var iconName: String {
        switch self {
        case .sunny:
            return "sun.max.fill"
        case .partlyCloudy:
            return "cloud.sun.fill"
        case .cloudy, .overcast:
            return "cloud.fill"
        case .foggy:
            return "cloud.fog.fill"
        case .drizzle:
            return "cloud.drizzle.fill"
        case .rainy:
            return "cloud.rain.fill"
        case .snowy:
            return "cloud.snow.fill"
        case .thunderstorm:
            return "cloud.bolt.fill"
        case .unknown:
            return "questionmark.circle"
        }
    }
    
    var description: String {
        switch self {
        case .sunny:
            return "Hot & Sunny"
        case .partlyCloudy:
            return "Pleasant"
        case .cloudy, .overcast:
            return "Cloudy"
        case .foggy:
            return "Foggy"
        case .drizzle, .rainy:
            return "Rainy"
        case .snowy:
            return "Cold & Snowy"
        case .thunderstorm:
            return "Stormy"
        case .unknown:
            return "Unknown"
        }
    }
    
    static func from(code: Int) -> WeatherCondition {
        switch code {
        case 0:
            return .sunny
        case 1, 2:
            return .partlyCloudy
        case 3:
            return .cloudy
        case 45, 48:
            return .foggy
        case 51, 53, 55:
            return .drizzle
        case 61, 63, 65, 80, 81, 82:
            return .rainy
        case 71, 73, 75, 77, 85, 86:
            return .snowy
        case 95, 96, 99:
            return .thunderstorm
        default:
            return .unknown
        }
    }
}

