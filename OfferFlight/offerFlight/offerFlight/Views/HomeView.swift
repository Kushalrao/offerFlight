//
//  HomeView.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import SwiftUI
import MapKit
import CoreText

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var searchQuery = ""
    @State private var sheetOffset: CGFloat = 400
    @State private var lastOffset: CGFloat = 400
    @FocusState private var isSearchFocused: Bool
    @State private var gradientIndex = 0
    @State private var animationOffset: CGFloat = 0
    @State private var textGradientOffset: CGFloat = 0
    @State private var isAnimatingTextOut = false
    @State private var animatedText = ""
    
    // Gradient color sets (light, low saturation colors)
    private let gradientSets: [[Color]] = [
        [Color(red: 0.9, green: 0.85, blue: 0.95), Color(red: 0.85, green: 0.9, blue: 0.98)],  // Soft purple to light blue
        [Color(red: 0.95, green: 0.9, blue: 0.85), Color(red: 0.9, green: 0.95, blue: 0.88)],  // Soft peach to mint
        [Color(red: 0.85, green: 0.95, blue: 0.92), Color(red: 0.9, green: 0.85, blue: 0.95)],  // Mint to lavender
        [Color(red: 0.98, green: 0.88, blue: 0.85), Color(red: 0.85, green: 0.92, blue: 0.98)],  // Soft coral to sky
        [Color(red: 0.88, green: 0.9, blue: 0.98), Color(red: 0.95, green: 0.88, blue: 0.9)],   // Light blue to rose
    ]
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    // Background Map (full screen when results available)
                    if let intent = viewModel.travelIntent, !viewModel.isSearching {
                        FlightMapView(
                            origin: intent.origin,
                            destination: intent.destination,
                            originCoords: viewModel.originCoords,
                            destCoords: viewModel.destCoords
                        )
                        .edgesIgnoringSafeArea(.all)
                    } else {
                        // Animated gradient background
                        AnimatedGradientBackground(
                            colors: gradientSets[gradientIndex],
                            animationOffset: animationOffset
                        )
                        .edgesIgnoringSafeArea(.all)
                        .onAppear {
                            startGradientAnimation()
                        }
                    }
                    
                    // Large text input overlay (when no results)
                    if !viewModel.hasSearched {
                        VStack(alignment: .leading, spacing: 0) {
                            // Large text input area with gradient
                            ZStack(alignment: .topLeading) {
                                if !isAnimatingTextOut {
                                    // Invisible TextEditor for input
                                    TextEditor(text: $searchQuery)
                                        .focused($isSearchFocused)
                                        .font(.system(size: 53, weight: .regular))
                                        .foregroundColor(.clear)
                                        .tint(.black)
                                        .frame(width: geometry.size.width * 0.88)
                                        .padding(.horizontal, 20)
                                        .padding(.top, geometry.safeAreaInsets.top + 20)
                                        .opacity(0.01) // Nearly invisible but still functional
                                    
                                    // Gradient text overlay (static position)
                                    Text(searchQuery.isEmpty ? "" : searchQuery)
                                        .font(.system(size: 53, weight: .regular))
                                        .frame(width: geometry.size.width * 0.88, alignment: .leading)
                                        .padding(.horizontal, 20)
                                        .padding(.top, geometry.safeAreaInsets.top + 20)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [
                                                    Color.black.opacity(0.9),
                                                    Color.black.opacity(0.5),
                                                    Color.black.opacity(0.9),
                                                    Color.black.opacity(0.5),
                                                    Color.black.opacity(0.9)
                                                ],
                                                startPoint: UnitPoint(x: textGradientOffset, y: 0),
                                                endPoint: UnitPoint(x: textGradientOffset + 1, y: 0)
                                            )
                                        )
                                        .allowsHitTesting(false)
                                } else {
                                    // Animated text exit
                                    AnimatedTextView(text: animatedText)
                                        .font(.system(size: 53, weight: .regular))
                                        .frame(width: geometry.size.width * 0.88, alignment: .leading)
                                        .padding(.horizontal, 20)
                                        .padding(.top, geometry.safeAreaInsets.top + 20)
                                }
                            }
                            
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if !isSearchFocused {
                                isSearchFocused = true
                            }
                        }
                    }
                    
                    // Loading indicator when searching (full screen)
                    if viewModel.isSearching {
                        VStack(spacing: 20) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Planning your trip...")
                                .font(.headline)
                                .foregroundColor(.black.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    
                    // Results Sheet
                    if viewModel.hasSearched && !viewModel.isSearching {
                        VStack(spacing: 0) {
                            // Drag handle
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.gray.opacity(0.4))
                                .frame(width: 40, height: 5)
                                .padding(.top, 8)
                                .padding(.bottom, 12)
                            
                            ScrollView {
                                VStack(spacing: 20) {
                                    if let intent = viewModel.travelIntent {
                                        // Trip Info
                                        tripInfoSection(intent: intent)
                                        
                                        // Weather Section
                                        if !viewModel.results.weatherForecast.isEmpty || viewModel.results.isLoadingWeather {
                                            weatherSection
                                        }
                                        
                                        // Destination Insights Section
                                        if viewModel.results.foodCostInfo != nil || viewModel.results.languageInfo != nil || viewModel.results.isLoadingInsights {
                                            destinationInsightsSection
                                        }
                                        
                                        // Results Sections
                                        if !viewModel.results.flights.isEmpty || viewModel.results.isLoadingFlights {
                                            flightsSection
                                        }
                                        
                                        if !viewModel.results.hotels.isEmpty || viewModel.results.isLoadingHotels {
                                            hotelsSection
                                        }
                                        
                                        if !viewModel.results.activities.isEmpty || viewModel.results.isLoadingActivities {
                                            activitiesSection
                                        }
                                    }
                                }
                                .padding(.bottom, 100)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemBackground))
                        .cornerRadius(16, corners: [.topLeft, .topRight])
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: -5)
                        .offset(y: max(80, sheetOffset))
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newOffset = lastOffset + value.translation.height
                                    sheetOffset = min(max(80, newOffset), geometry.size.height - 150)
                                }
                                .onEnded { value in
                                    lastOffset = sheetOffset
                                    
                                    let screenHeight = geometry.size.height
                                    let third = screenHeight / 3
                                    
                                    if sheetOffset < third {
                                        withAnimation(.spring()) {
                                            sheetOffset = 80
                                            lastOffset = 80
                                        }
                                    } else if sheetOffset < third * 2 {
                                        withAnimation(.spring()) {
                                            sheetOffset = screenHeight / 2
                                            lastOffset = screenHeight / 2
                                        }
                                    } else {
                                        withAnimation(.spring()) {
                                            sheetOffset = screenHeight - 150
                                            lastOffset = screenHeight - 150
                                        }
                                    }
                                }
                        )
                    }
                    
                    // Search Button (sticky above keyboard)
                    if isSearchFocused && !searchQuery.isEmpty && !isAnimatingTextOut {
                        VStack {
                            Spacer()
                            
                            Button(action: {
                                animateTextAndSearch()
                            }) {
                                Text("Search")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.white)
                                    .foregroundColor(.black)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 8)
                            .background(Color(.systemBackground))
                        }
                    }
                }
                .navigationTitle(viewModel.travelIntent?.destination ?? "")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
    
    private var welcomeSection: some View {
        VStack {
            Spacer()
        }
    }
    
    private var loadingSection: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Planning your trip...")
                .font(.headline)
            Text("Analyzing your request with AI")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 100)
    }
    
    private func tripInfoSection(intent: TravelIntent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("From")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(intent.origin)
                        .font(.headline)
                    Text(intent.originAirportCode)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.blue)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("To")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(intent.destination)
                        .font(.headline)
                    Text(intent.destinationAirportCode)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Departure")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDate(intent.departureDate))
                        .font(.subheadline)
                }
                
                Spacer()
                
                if let returnDate = intent.returnDate {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Return")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(formatDate(returnDate))
                            .font(.subheadline)
                    }
                }
            }
            
            HStack {
                Image(systemName: "person.2.fill")
                    .foregroundColor(.secondary)
                Text("\(intent.adults + intent.children) Traveler\(intent.adults + intent.children > 1 ? "s" : "")")
                    .font(.subheadline)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private var weatherSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "cloud.sun.fill")
                    .foregroundColor(.orange)
                Text("Weather Forecast")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                if viewModel.results.isLoadingWeather {
                    ProgressView()
                }
            }
            .padding(.horizontal)
            
            if let error = viewModel.results.weatherError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.results.weatherForecast) { weather in
                            WeatherDayCard(weather: weather)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var destinationInsightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.purple)
                Text("Destination Info")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                if viewModel.results.isLoadingInsights {
                    ProgressView()
                }
            }
            .padding(.horizontal)
            
            if let error = viewModel.results.insightsError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            } else {
                VStack(spacing: 12) {
                    if let foodCost = viewModel.results.foodCostInfo {
                        HStack(spacing: 12) {
                            Image(systemName: "fork.knife")
                                .font(.title2)
                                .foregroundColor(.orange)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Eating Out")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text(foodCost)
                                    .font(.body)
                                    .fontWeight(.medium)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    if let language = viewModel.results.languageInfo {
                        HStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Languages Spoken")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text(language)
                                    .font(.body)
                                    .fontWeight(.medium)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var flightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "airplane")
                    .foregroundColor(.blue)
                Text("Flights")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                if viewModel.results.isLoadingFlights {
                    ProgressView()
                }
            }
            .padding(.horizontal)
            
            if let error = viewModel.results.flightError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.results.flights) { flight in
                            CompactFlightCard(flight: flight, dictionaries: viewModel.dictionaries ?? Dictionaries(locations: [:], aircraft: [:], currencies: [:], carriers: [:]))
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var hotelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "building.2")
                    .foregroundColor(.green)
                Text("Hotels")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                if viewModel.results.isLoadingHotels {
                    ProgressView()
                }
            }
            .padding(.horizontal)
            
            if let error = viewModel.results.hotelError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.results.hotels) { hotel in
                            CompactHotelCard(hotel: hotel)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "map")
                    .foregroundColor(.orange)
                Text("Things to Do")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                if viewModel.results.isLoadingActivities {
                    ProgressView()
                }
            }
            .padding(.horizontal)
            
            if let error = viewModel.results.activityError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.results.activities) { activity in
                            CompactActivityCard(activity: activity)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    
    private func animateTextAndSearch() {
        isSearchFocused = false
        let queryToSearch = searchQuery // Capture the query before clearing
        animatedText = searchQuery
        isAnimatingTextOut = true
        
        // Wait for animation to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            // Perform search with captured query
            Task {
                await viewModel.searchTravel(query: queryToSearch)
            }
            searchQuery = ""
            isAnimatingTextOut = false
            animatedText = ""
        }
    }
    
    private func performSearch() {
        guard !searchQuery.isEmpty else { return }
        Task {
            await viewModel.searchTravel(query: searchQuery)
        }
    }
    
    private func startGradientAnimation() {
        // Background gradient animation
        Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { timer in
            withAnimation(.easeInOut(duration: 0.4)) {
                animationOffset += 1
                gradientIndex = (gradientIndex + 1) % gradientSets.count
            }
        }
        
        // Text gradient animation
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            withAnimation(.linear(duration: 0.05)) {
                textGradientOffset += 0.02
                if textGradientOffset > 1 {
                    textGradientOffset = 0
                }
            }
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return dateString
    }
}

// MARK: - Flight Map View

struct FlightMapView: View {
    let origin: String
    let destination: String
    let originCoords: CLLocationCoordinate2D?
    let destCoords: CLLocationCoordinate2D?
    
    var body: some View {
        ZStack {
            if let originCoords = originCoords, let destCoords = destCoords {
                FlightMapRepresentable(origin: originCoords, destination: destCoords)
            } else {
                Color(.systemGray6)
                    .overlay(
                        VStack {
                            ProgressView()
                            Text("Loading map...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    )
            }
        }
    }
}

struct FlightMapRepresentable: UIViewRepresentable {
    let origin: CLLocationCoordinate2D
    let destination: CLLocationCoordinate2D
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.isUserInteractionEnabled = false
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.removeAnnotations(mapView.annotations)
        mapView.removeOverlays(mapView.overlays)
        
        // Add annotations
        let originAnnotation = MKPointAnnotation()
        originAnnotation.coordinate = origin
        originAnnotation.title = "From"
        
        let destAnnotation = MKPointAnnotation()
        destAnnotation.coordinate = destination
        destAnnotation.title = "To"
        
        mapView.addAnnotations([originAnnotation, destAnnotation])
        
        // Add arc overlay (geodesic polyline)
        let polyline = MKGeodesicPolyline(coordinates: [origin, destination], count: 2)
        mapView.addOverlay(polyline)
        
        // Set region to show both points
        let midLat = (origin.latitude + destination.latitude) / 2
        let midLon = (origin.longitude + destination.longitude) / 2
        let latDelta = abs(origin.latitude - destination.latitude) * 2.5
        let lonDelta = abs(origin.longitude - destination.longitude) * 2.5
        
        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: midLat, longitude: midLon),
            span: MKCoordinateSpan(latitudeDelta: max(latDelta, 10), longitudeDelta: max(lonDelta, 10))
        )
        
        mapView.setRegion(region, animated: false)
        mapView.delegate = context.coordinator
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKGeodesicPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 3
                renderer.lineDashPattern = [2, 5]
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

// MARK: - Weather Card

struct WeatherDayCard: View {
    let weather: DailyWeather
    
    var body: some View {
        VStack(spacing: 8) {
            Text(weather.formattedDate)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Image(systemName: weather.condition.iconName)
                .font(.system(size: 32))
                .foregroundColor(.orange)
                .frame(height: 40)
            
            Text(weather.temperatureRange)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            Text(weather.condition.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(width: 120)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Compact Cards

struct CompactFlightCard: View {
    let flight: FlightOffer
    let dictionaries: Dictionaries
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Airline name
            if let carrierCode = flight.validatingAirlineCodes.first,
               let carriers = dictionaries.carriers,
               let carrier = carriers[carrierCode] {
                Text(carrier)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .lineLimit(1)
            }
            
            HStack {
                Text(flight.itineraries.first?.segments.first?.departure.iataCode ?? "")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)
                
                Text(flight.itineraries.first?.segments.last?.arrival.iataCode ?? "")
                    .font(.title3)
                    .fontWeight(.bold)
            }
            
            Text(flight.price.formattedPrice)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.green)
            
            if let duration = flight.itineraries.first?.duration {
                Text(formatDuration(duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text("\(flight.itineraries.first?.segments.count ?? 0) stop\(flight.itineraries.first?.segments.count ?? 0 == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 200)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func formatDuration(_ duration: String) -> String {
        let cleaned = duration.replacingOccurrences(of: "PT", with: "")
        let hours = cleaned.components(separatedBy: "H").first ?? ""
        let minutes = cleaned.components(separatedBy: "H").last?.replacingOccurrences(of: "M", with: "") ?? ""
        return "\(hours)h \(minutes)m"
    }
}

struct CompactHotelCard: View {
    let hotel: GoogleHotelProperty
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let images = hotel.images, let firstImage = images.first,
               let imageURL = firstImage.thumbnail ?? firstImage.original {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 200, height: 120)
                .clipped()
                .cornerRadius(8)
            }
            
            Text(hotel.name)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
            
            if let rating = hotel.rating {
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text(String(format: "%.1f", rating))
                        .font(.caption)
                }
            }
            
            if let price = hotel.pricePerNight {
                Text(price.formattedPrice)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
        }
        .frame(width: 200)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

struct CompactActivityCard: View {
    let activity: Activity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let pictures = activity.pictures, let firstPic = pictures.first {
                AsyncImage(url: URL(string: firstPic)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 200, height: 120)
                .clipped()
                .cornerRadius(8)
            }
            
            Text(activity.name)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
            
            if let rating = activity.rating {
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text(rating)
                        .font(.caption)
                }
            }
            
            if let price = activity.price?.amount {
                Text("€\(price)")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
        }
        .frame(width: 200)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Animated Text View (Simple Fade Up)

struct AnimatedTextView: View {
    let text: String
    @State private var animationProgress: Double = 0
    
    var body: some View {
        // Keep layout intact, animate entire text block
        Text(text)
            .font(.system(size: 53, weight: .regular))
            .foregroundColor(.black)
            .offset(y: -100 * animationProgress)
            .opacity(1 - animationProgress)
            .onAppear {
                withAnimation(.easeOut(duration: 0.4)) {
                    animationProgress = 1.0
                }
            }
    }
}

// MARK: - Animated Gradient Background

struct AnimatedGradientBackground: View {
    let colors: [Color]
    let animationOffset: CGFloat
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: colors,
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // Ripple effect overlay
                LinearGradient(
                    colors: [
                        colors[1].opacity(0.3),
                        colors[0].opacity(0.3)
                    ],
                    startPoint: .bottom,
                    endPoint: .top
                )
                .offset(y: animationOffset * geometry.size.height)
                .mask(
                    LinearGradient(
                        colors: [.clear, .white, .clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                    .offset(y: animationOffset * geometry.size.height * 0.5)
                )
            }
        }
    }
}

#Preview {
    HomeView()
}

