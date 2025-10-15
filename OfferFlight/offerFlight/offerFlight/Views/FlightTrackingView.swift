//
//  FlightTrackingView.swift
//  offerFlight
//
//  Created by Kushal on 10/10/25.
//

import SwiftUI
import MapKit

struct FlightTrackingView: View {
    @StateObject private var viewModel = FlightTrackingViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                if !viewModel.state.hasSearched {
                    // Search form
                    searchFormView
                } else if let flight = viewModel.state.trackedFlight {
                    // Flight tracking view with map
                    flightTrackingView(flight: flight)
                }
                
                // Loading overlay
                if viewModel.state.isSearching {
                    loadingView
                }
            }
            .navigationTitle("Track Flight")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: 
                viewModel.state.hasSearched ? 
                Button(action: {
                    viewModel.state = FlightTrackingState()
                    viewModel.searchRequest = FlightTrackRequest()
                    viewModel.stopAutoRefresh()
                }) {
                    Image(systemName: "arrow.counterclockwise")
                } : nil
            )
        }
    }
    
    // MARK: - Search Form
    
    private var searchFormView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Image(systemName: "location.fill.viewfinder")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Track Your Flight")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Enter flight details to track in real-time")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // Input fields
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Flight Number")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("e.g., AA123, UAL456", text: $viewModel.searchRequest.flightNumber)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.allCharacters)
                            .disableAutocorrection(true)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Flight Date")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        DatePicker(
                            "",
                            selection: $viewModel.searchRequest.date,
                            in: Calendar.current.date(byAdding: .day, value: -7, to: Date())!...Calendar.current.date(byAdding: .day, value: 7, to: Date())!,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                // Error message
                if let error = viewModel.state.errorMessage {
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
                // Search button
                Button(action: {
                    Task {
                        await viewModel.searchFlight()
                    }
                }) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Track Flight")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.searchRequest.isValid ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(!viewModel.searchRequest.isValid)
            }
            .padding()
        }
    }
    
    // MARK: - Flight Tracking View
    
    private func flightTrackingView(flight: TrackedFlight) -> some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Map View
                FlightTrackingMapView(
                    flight: flight,
                    flightTrack: viewModel.state.flightTrack
                )
                .frame(height: geometry.size.height * 0.4)
                
                // Flight Info Cards
                ScrollView {
                    VStack(spacing: 16) {
                        // Status Card
                        statusCard(flight: flight)
                        
                        // Times Card
                        timesCard(flight: flight)
                        
                        // Position Card (if available)
                        if let position = flight.lastPosition {
                            positionCard(position: position)
                        }
                        
                        // Airport Info Card
                        airportInfoCard(flight: flight)
                        
                        // Route Card
                        routeCard(flight: flight)
                    }
                    .padding()
                }
                .refreshable {
                    await viewModel.refreshFlightData()
                }
            }
        }
    }
    
    // MARK: - Status Card
    
    private func statusCard(flight: TrackedFlight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "airplane")
                    .foregroundColor(.blue)
                Text("Flight Status")
                    .font(.headline)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(flight.ident ?? "Unknown")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if let airline = flight.flightOperator {
                        Text(airline)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                let status = FlightStatus.from(flight.status)
                Text(status.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(status.color).opacity(0.2))
                    .foregroundColor(Color(status.color))
                    .cornerRadius(8)
            }
            
            Divider()
            
            HStack {
                if let aircraft = flight.aircraftType {
                    Label(aircraft, systemImage: "airplane.circle")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let registration = flight.registration {
                    Text(registration)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Times Card
    
    private func timesCard(flight: TrackedFlight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "clock")
                    .foregroundColor(.orange)
                Text("Flight Times")
                    .font(.headline)
            }
            
            // Departure
            VStack(alignment: .leading, spacing: 8) {
                Text("Departure")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 16) {
                    timeItem(label: "Scheduled", time: viewModel.formatTime(flight.scheduledOff))
                    timeItem(label: "Estimated", time: viewModel.formatTime(flight.estimatedOff))
                    timeItem(label: "Actual", time: viewModel.formatTime(flight.actualOff))
                }
            }
            
            Divider()
            
            // Arrival
            VStack(alignment: .leading, spacing: 8) {
                Text("Arrival")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 16) {
                    timeItem(label: "Scheduled", time: viewModel.formatTime(flight.scheduledOn))
                    timeItem(label: "Estimated", time: viewModel.formatTime(flight.estimatedOn))
                    timeItem(label: "Actual", time: viewModel.formatTime(flight.actualOn))
                }
            }
            
            // Progress
            if let progress = flight.progressPercent {
                Divider()
                
                HStack {
                    Text("Progress")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(progress)%")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                ProgressView(value: Double(progress), total: 100.0)
                    .tint(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func timeItem(label: String, time: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(time)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    // MARK: - Position Card
    
    private func positionCard(position: FlightPosition) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.green)
                Text("Current Position")
                    .font(.headline)
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                positionItem(icon: "arrow.up", label: "Altitude", value: position.formattedAltitude)
                positionItem(icon: "speedometer", label: "Speed", value: position.formattedSpeed)
                positionItem(icon: "location.north.fill", label: "Heading", value: position.formattedHeading)
                
                if let lat = position.latitude, let lon = position.longitude {
                    positionItem(icon: "map", label: "Coordinates", value: String(format: "%.2f, %.2f", lat, lon))
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func positionItem(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
        }
    }
    
    // MARK: - Airport Info Card
    
    private func airportInfoCard(flight: TrackedFlight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "building.2")
                    .foregroundColor(.purple)
                Text("Airport Information")
                    .font(.headline)
            }
            
            HStack(spacing: 20) {
                // Origin
                VStack(alignment: .leading, spacing: 8) {
                    Text("Departure")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(flight.origin?.code ?? "N/A")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    if let city = flight.origin?.city {
                        Text(city)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let gate = flight.gateOrigin, let terminal = flight.terminalOrigin {
                        Text("Gate \(gate), Terminal \(terminal)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    } else if let gate = flight.gateOrigin {
                        Text("Gate \(gate)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)
                
                Spacer()
                
                // Destination
                VStack(alignment: .trailing, spacing: 8) {
                    Text("Arrival")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(flight.destination?.code ?? "N/A")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    if let city = flight.destination?.city {
                        Text(city)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let gate = flight.gateDestination, let terminal = flight.terminalDestination {
                        Text("Gate \(gate), Terminal \(terminal)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    } else if let gate = flight.gateDestination {
                        Text("Gate \(gate)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            if let baggage = flight.baggage {
                Divider()
                
                HStack {
                    Image(systemName: "suitcase")
                        .foregroundColor(.orange)
                    Text("Baggage Claim: \(baggage)")
                        .font(.subheadline)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Route Card
    
    private func routeCard(flight: TrackedFlight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "map")
                    .foregroundColor(.orange)
                Text("Route")
                    .font(.headline)
                
                Spacer()
                
                if viewModel.state.isLoadingTrack {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            HStack {
                Text("\(flight.origin?.code ?? "---") → \(flight.destination?.code ?? "---")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if !viewModel.state.flightTrack.isEmpty {
                    Text("\(viewModel.state.flightTrack.count) waypoints")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        ZStack {
            Color.black.opacity(0.3)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                Text("Tracking flight...")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(32)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
}

// MARK: - Flight Tracking Map View

struct FlightTrackingMapView: UIViewRepresentable {
    let flight: TrackedFlight
    let flightTrack: [FlightPosition]
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.removeAnnotations(mapView.annotations)
        mapView.removeOverlays(mapView.overlays)
        
        var annotations: [MKPointAnnotation] = []
        var coordinates: [CLLocationCoordinate2D] = []
        
        // Add current position if available
        if let position = flight.lastPosition?.coordinate {
            let annotation = MKPointAnnotation()
            annotation.coordinate = position
            annotation.title = "Current Position"
            annotation.subtitle = flight.ident
            annotations.append(annotation)
            coordinates.append(position)
        }
        
        // Add track coordinates
        for position in flightTrack {
            if let coord = position.coordinate {
                coordinates.append(coord)
            }
        }
        
        // Add origin airport marker (approximate)
        // Note: We don't have exact coordinates, so we skip this for now
        
        mapView.addAnnotations(annotations)
        
        // Add flight path if we have track data
        if coordinates.count > 1 {
            let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
            mapView.addOverlay(polyline)
        }
        
        // Set region
        if let firstCoord = coordinates.first {
            let region = MKCoordinateRegion(
                center: firstCoord,
                span: MKCoordinateSpan(latitudeDelta: 10.0, longitudeDelta: 10.0)
            )
            mapView.setRegion(region, animated: true)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 3
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            let identifier = "FlightAnnotation"
            
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
            
            if annotationView == nil {
                annotationView = MKAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
            } else {
                annotationView?.annotation = annotation
            }
            
            // Use airplane icon for current position
            annotationView?.image = UIImage(systemName: "airplane.circle.fill")?.withTintColor(.systemBlue, renderingMode: .alwaysOriginal)
            
            return annotationView
        }
    }
}

#Preview {
    FlightTrackingView()
}

