//
//  FlightTrackingViewModel.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import Foundation
import CoreLocation
import Combine

@MainActor
class FlightTrackingViewModel: ObservableObject {
    @Published var searchRequest = FlightTrackRequest()
    @Published var state = FlightTrackingState()
    @Published var autoRefreshEnabled = false
    
    private let flightAwareService = FlightAwareAPIService.shared
    private var refreshTimer: Timer?
    
    // MARK: - Search Flight
    
    func searchFlight() async {
        guard searchRequest.isValid else {
            state.errorMessage = "Please enter a valid flight number"
            return
        }
        
        state.isSearching = true
        state.errorMessage = nil
        state.hasSearched = true
        
        print("🔍 Searching for flight: \(searchRequest.flightNumber)")
        
        do {
            let flight = try await flightAwareService.searchFlightByNumber(
                flightNumber: searchRequest.flightNumber,
                date: searchRequest.date
            )
            
            state.trackedFlight = flight
            state.isSearching = false
            
            // If flight has an ID, fetch the track
            if let flightId = flight.faFlightId {
                await fetchFlightTrack(flightId: flightId)
            }
            
            // Enable auto-refresh if flight is active
            if let status = flight.status, status.lowercased().contains("active") || status.lowercased().contains("enroute") {
                startAutoRefresh()
            }
            
        } catch {
            print("❌ Flight search error: \(error.localizedDescription)")
            state.errorMessage = error.localizedDescription
            state.isSearching = false
        }
    }
    
    // MARK: - Fetch Flight Track
    
    func fetchFlightTrack(flightId: String) async {
        state.isLoadingTrack = true
        
        do {
            let positions = try await flightAwareService.getFlightTrack(faFlightId: flightId)
            state.flightTrack = positions
            state.isLoadingTrack = false
        } catch {
            print("❌ Track fetch error: \(error.localizedDescription)")
            state.isLoadingTrack = false
            // Don't show error to user, track might not be available yet
        }
    }
    
    // MARK: - Refresh Flight Data
    
    func refreshFlightData() async {
        guard let flight = state.trackedFlight,
              let flightId = flight.faFlightId else {
            return
        }
        
        do {
            // Refresh flight info
            let updatedFlight = try await flightAwareService.searchFlightByNumber(
                flightNumber: flight.ident ?? searchRequest.flightNumber,
                date: searchRequest.date
            )
            state.trackedFlight = updatedFlight
            
            // Refresh track
            await fetchFlightTrack(flightId: flightId)
            
        } catch {
            print("❌ Refresh error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Auto-Refresh
    
    func startAutoRefresh() {
        autoRefreshEnabled = true
        refreshTimer?.invalidate()
        
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshFlightData()
            }
        }
    }
    
    func stopAutoRefresh() {
        autoRefreshEnabled = false
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
    
    // MARK: - Formatting Helpers
    
    func formatTime(_ timeString: String?) -> String {
        guard let timeString = timeString else { return "N/A" }
        
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timeString) else { return timeString }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "HH:mm"
        displayFormatter.timeZone = TimeZone.current
        
        return displayFormatter.string(from: date)
    }
    
    func formatDateTime(_ timeString: String?) -> String {
        guard let timeString = timeString else { return "N/A" }
        
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: timeString) else { return timeString }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MMM d, HH:mm"
        displayFormatter.timeZone = TimeZone.current
        
        return displayFormatter.string(from: date)
    }
    
    // MARK: - Map Helpers
    
    func getMapRegion() -> (center: CLLocationCoordinate2D, span: Double)? {
        guard let flight = state.trackedFlight else { return nil }
        
        // If we have a current position, center on that
        if let position = flight.lastPosition?.coordinate {
            return (center: position, span: 5.0)
        }
        
        // Otherwise, try to center between origin and destination
        // This would require airport coordinates, which we don't have in the current model
        // For now, return nil and let the view handle it
        return nil
    }
    
    // MARK: - Cleanup
    
    deinit {
        refreshTimer?.invalidate()
    }
}

