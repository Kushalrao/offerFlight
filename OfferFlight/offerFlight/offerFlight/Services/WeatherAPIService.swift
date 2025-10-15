//
//  WeatherAPIService.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation
import CoreLocation

class WeatherAPIService {
    static let shared = WeatherAPIService()
    
    private let baseURL = "https://api.open-meteo.com/v1/forecast"
    
    private init() {}
    
    func getWeatherForecast(
        latitude: Double,
        longitude: Double,
        startDate: String,
        endDate: String
    ) async throws -> [DailyWeather] {
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "start_date", value: startDate),
            URLQueryItem(name: "end_date", value: endDate),
            URLQueryItem(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        
        guard let url = components?.url else {
            throw WeatherAPIError.invalidURL
        }
        
        print("🌤️ Weather API Request: \(url.absoluteString)")
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherAPIError.invalidResponse
        }
        
        print("🌤️ Weather API Status Code: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Weather API Error: \(errorMessage)")
            throw WeatherAPIError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
        
        // Convert to DailyWeather array
        var dailyWeatherArray: [DailyWeather] = []
        for i in 0..<weatherResponse.daily.time.count {
            let weather = DailyWeather(
                date: weatherResponse.daily.time[i],
                temperatureMax: weatherResponse.daily.temperatureMax[i],
                temperatureMin: weatherResponse.daily.temperatureMin[i],
                weatherCode: weatherResponse.daily.weatherCode[i]
            )
            dailyWeatherArray.append(weather)
        }
        
        print("✅ Weather forecast retrieved: \(dailyWeatherArray.count) days")
        
        return dailyWeatherArray
    }
}

// MARK: - Weather API Errors

enum WeatherAPIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int, String)
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid weather API URL"
        case .invalidResponse:
            return "Invalid response from weather API"
        case .serverError(let code, let message):
            return "Weather API Error \(code): \(message)"
        case .noData:
            return "No weather data available"
        }
    }
}

