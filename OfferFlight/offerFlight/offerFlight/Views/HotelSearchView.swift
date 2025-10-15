//
//  HotelSearchView.swift
//  offerFlight
//
//  Created by Kushal on 07/10/25.
//

import SwiftUI
import MapKit

// MARK: - Hotel Search View (Main Entry)

struct HotelSearchView: View {
    @State private var selectedCityName: String = ""
    @State private var selectedQuery: String = ""
    @State private var checkInDate = Date()
    @State private var checkOutDate = Date().addingTimeInterval(86400) // Next day
    @State private var adults = 2
    @State private var children = 0
    @State private var showingCityPicker = false
    @State private var navigateToResults = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    searchForm
                    searchButton
                }
                .padding()
            }
            .navigationTitle("Hotel Search")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingCityPicker) {
                CityPickerView(selectedCityName: $selectedCityName, selectedQuery: $selectedQuery)
            }
            .background(
                NavigationLink(
                    destination: HotelResultsView(
                        cityName: selectedCityName,
                        query: selectedQuery,
                        checkInDate: checkInDate,
                        checkOutDate: checkOutDate,
                        adults: adults,
                        children: children
                    ),
                    isActive: $navigateToResults
                ) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "building.2.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Find Your Perfect Stay")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Search hotels worldwide with real-time availability")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var searchForm: some View {
        VStack(spacing: 16) {
            // City Selection
            VStack(alignment: .leading, spacing: 8) {
                Label("Destination", systemImage: "location.fill")
                    .font(.headline)
                
                Button(action: {
                    showingCityPicker = true
                }) {
                    HStack {
                        if selectedCityName.isEmpty {
                            Text("Select a city")
                                .foregroundColor(.gray)
                        } else {
                            Text(selectedCityName)
                                .foregroundColor(.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
            
            // Dates
            VStack(alignment: .leading, spacing: 12) {
                Label("Dates", systemImage: "calendar")
                    .font(.headline)
                
                HStack(spacing: 12) {
                    DatePicker("Check-in", selection: $checkInDate, in: Date()..., displayedComponents: .date)
                        .datePickerStyle(.compact)
                    
                    Image(systemName: "arrow.right")
                        .foregroundColor(.gray)
                    
                    DatePicker("Check-out", selection: $checkOutDate, in: checkInDate.addingTimeInterval(86400)..., displayedComponents: .date)
                        .datePickerStyle(.compact)
                }
            }
            
            // Guests
            VStack(alignment: .leading, spacing: 12) {
                Label("Guests", systemImage: "person.2.fill")
                    .font(.headline)
                
                HStack(spacing: 16) {
                    Stepper("Adults: \(adults)", value: $adults, in: 1...9)
                        .font(.subheadline)
                    
                    Stepper("Children: \(children)", value: $children, in: 0...9)
                        .font(.subheadline)
                }
            }
        }
    }
    
    private var searchButton: some View {
        Button(action: performSearch) {
            HStack {
                Image(systemName: "magnifyingglass")
                Text("Search Hotels")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(selectedCityName.isEmpty ? Color.gray : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(selectedCityName.isEmpty)
    }
    
    private func performSearch() {
        navigateToResults = true
    }
}

// MARK: - City Picker

struct CityPickerView: View {
    @Binding var selectedCityName: String
    @Binding var selectedQuery: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var filteredCities: [(name: String, query: String)] {
        if searchText.isEmpty {
            return GoogleHotelSearchParameters.popularCities.sorted { $0.name < $1.name }
        } else {
            return GoogleHotelSearchParameters.popularCities
                .filter { $0.name.localizedCaseInsensitiveContains(searchText) }
                .sorted { $0.name < $1.name }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                List {
                    ForEach(filteredCities, id: \.name) { city in
                        Button(action: {
                            selectedCityName = city.name
                            selectedQuery = city.query
                            dismiss()
                        }) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(city.name)
                                        .font(.body)
                                }
                                Spacer()
                                if selectedCityName == city.name {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
            .navigationTitle("Select City")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Hotel Results View with Map

struct HotelResultsView: View {
    let cityName: String
    let query: String
    let checkInDate: Date
    let checkOutDate: Date
    let adults: Int
    let children: Int
    
    @StateObject private var apiService = GoogleHotelAPIService.shared
    @State private var searchResults: [GoogleHotelProperty] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var region: MKCoordinateRegion
    @State private var sheetOffset: CGFloat = 400
    @State private var lastOffset: CGFloat = 400
    @State private var selectedHotel: GoogleHotelProperty?
    @State private var showingHotelDetail = false
    
    init(cityName: String, query: String, checkInDate: Date, checkOutDate: Date, adults: Int, children: Int) {
        self.cityName = cityName
        self.query = query
        self.checkInDate = checkInDate
        self.checkOutDate = checkOutDate
        self.adults = adults
        self.children = children
        
        // Default region (will be updated after fetching results)
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        ))
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Map View
                if !searchResults.isEmpty && !isLoading {
                    HotelMapView(hotels: searchResults, region: $region) { hotel in
                        selectedHotel = hotel
                        showingHotelDetail = true
                    }
                    .edgesIgnoringSafeArea(.all)
                } else {
                    Color(.systemBackground)
                        .edgesIgnoringSafeArea(.all)
                }
                
                // Draggable Sheet with List
                VStack(spacing: 0) {
                    // Sheet Handle
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 40, height: 5)
                        .padding(.top, 8)
                        .padding(.bottom, 12)
                    
                    if isLoading {
                        VStack(spacing: 24) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .padding(.bottom, 8)
                            Text("Searching hotels in \(cityName)...")
                                .font(.headline)
                            Text("Finding the best properties for you")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else if let error = errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 48))
                                .foregroundColor(.red)
                            Text("Error")
                                .font(.headline)
                                .foregroundColor(.red)
                            Text(error)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding()
                    } else if !searchResults.isEmpty {
                        // Header
                        HStack {
                            Text("Hotels in \(cityName)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Spacer()
                            Text("\(searchResults.count)")
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        
                        // Hotels List
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(searchResults) { hotel in
                                    GoogleHotelCard(hotel: hotel) {
                                        selectedHotel = hotel
                                        showingHotelDetail = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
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
                            
                            // Snap to positions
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
        }
        .navigationTitle("Hotel Search")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await performSearch()
        }
        .sheet(isPresented: $showingHotelDetail) {
            if let hotel = selectedHotel {
                GoogleHotelDetailSheet(hotel: hotel)
            }
        }
    }
    
    private func performSearch() async {
        isLoading = true
        errorMessage = nil
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        var parameters = GoogleHotelSearchParameters()
        parameters.query = query
        parameters.checkInDate = dateFormatter.string(from: checkInDate)
        parameters.checkOutDate = dateFormatter.string(from: checkOutDate)
        parameters.adults = adults
        parameters.children = children
        
        do {
            let response = try await apiService.searchHotels(parameters: parameters)
            await MainActor.run {
                self.searchResults = response.properties ?? []
                
                // Update map region based on first hotel with coordinates
                if let firstHotel = searchResults.first(where: { $0.gpsCoordinates != nil }),
                   let coords = firstHotel.gpsCoordinates {
                    self.region = MKCoordinateRegion(
                        center: CLLocationCoordinate2D(latitude: coords.latitude, longitude: coords.longitude),
                        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                    )
                }
                
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}

// MARK: - Hotel Map View

struct HotelMapView: UIViewRepresentable {
    let hotels: [GoogleHotelProperty]
    @Binding var region: MKCoordinateRegion
    let onHotelSelected: (GoogleHotelProperty) -> Void
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = false
        mapView.setRegion(region, animated: false)
        
        mapView.register(GoogleHotelPillAnnotationView.self, forAnnotationViewWithReuseIdentifier: "GoogleHotelPill")
        mapView.register(GoogleHotelClusterAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier)
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        let currentAnnotations = mapView.annotations.compactMap { $0 as? GoogleHotelAnnotation }
        let currentHotelIds = Set(currentAnnotations.map { $0.hotel.id })
        let newHotelIds = Set(hotels.map { $0.id })
        
        if currentHotelIds != newHotelIds {
            mapView.removeAnnotations(currentAnnotations)
            
            let annotations = hotels.compactMap { hotel -> GoogleHotelAnnotation? in
                guard let coords = hotel.gpsCoordinates else { return nil }
                return GoogleHotelAnnotation(
                    hotel: hotel,
                    coordinate: CLLocationCoordinate2D(latitude: coords.latitude, longitude: coords.longitude)
                )
            }
            mapView.addAnnotations(annotations)
        }
        
        if mapView.region.center.latitude != region.center.latitude ||
           mapView.region.center.longitude != region.center.longitude {
            mapView.setRegion(region, animated: true)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        let parent: HotelMapView
        
        init(_ parent: HotelMapView) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            parent.region = mapView.region
            DispatchQueue.main.async {
                mapView.setNeedsDisplay()
            }
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let cluster = annotation as? MKClusterAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier, for: cluster) as! GoogleHotelClusterAnnotationView
                view.configure(with: cluster)
                return view
            } else if let hotelAnnotation = annotation as? GoogleHotelAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "GoogleHotelPill", for: hotelAnnotation) as! GoogleHotelPillAnnotationView
                view.configure(with: hotelAnnotation.hotel)
                view.onTap = { [weak self] in
                    self?.parent.onHotelSelected(hotelAnnotation.hotel)
                }
                return view
            }
            
            return nil
        }
    }
}

// MARK: - Hotel Annotation

class GoogleHotelAnnotation: NSObject, MKAnnotation {
    let hotel: GoogleHotelProperty
    var coordinate: CLLocationCoordinate2D
    var title: String?
    var subtitle: String?
    
    init(hotel: GoogleHotelProperty, coordinate: CLLocationCoordinate2D) {
        self.hotel = hotel
        self.coordinate = coordinate
        self.title = hotel.name
        
        if let price = hotel.pricePerNight {
            self.subtitle = price.formattedPrice
        }
        
        super.init()
    }
}

// MARK: - Hotel Pill Annotation View

class GoogleHotelPillAnnotationView: MKAnnotationView {
    var onTap: (() -> Void)?
    private var blurView: UIVisualEffectView?
    private var label: UILabel?
    
    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        setupPillView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupPillView()
    }
    
    private func setupPillView() {
        frame = CGRect(x: 0, y: 0, width: 100, height: 40)
        centerOffset = CGPoint(x: 0, y: -20)
        clusteringIdentifier = "googleHotelCluster"
        backgroundColor = .clear
        layer.cornerRadius = 20
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 4
        
        let blurEffect = UIBlurEffect(style: .dark)
        blurView = UIVisualEffectView(effect: blurEffect)
        blurView?.frame = bounds
        blurView?.layer.cornerRadius = 20
        blurView?.clipsToBounds = true
        blurView?.alpha = 0.7
        if let blurView = blurView {
            addSubview(blurView)
        }
        
        label = UILabel()
        label?.textAlignment = .center
        label?.font = .systemFont(ofSize: 14, weight: .medium)
        label?.numberOfLines = 2
        label?.textColor = .systemGreen
        if let label = label {
            addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
                label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
                label.topAnchor.constraint(equalTo: topAnchor, constant: 8),
                label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
            ])
        }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(pillTapped))
        addGestureRecognizer(tapGesture)
        canShowCallout = false
    }
    
    func configure(with hotel: GoogleHotelProperty) {
        clusteringIdentifier = "googleHotelCluster"
        blurView?.frame = bounds
        
        var text = ""
        if let rating = hotel.rating {
            text += "★ \(String(format: "%.1f", rating))\n"
        }
        if let price = hotel.pricePerNight?.formattedPrice {
            text += price
        }
        
        if text.isEmpty {
            text = "Hotel"
        }
        
        label?.text = text
    }
    
    @objc private func pillTapped() {
        onTap?()
    }
}

// MARK: - Hotel Cluster Annotation View

class GoogleHotelClusterAnnotationView: MKAnnotationView {
    private var blurView: UIVisualEffectView?
    private var label: UILabel?
    
    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        setupClusterView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupClusterView()
    }
    
    private func setupClusterView() {
        frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        centerOffset = CGPoint(x: 0, y: -30)
        backgroundColor = .clear
        layer.cornerRadius = 30
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 4
        
        let blurEffect = UIBlurEffect(style: .dark)
        blurView = UIVisualEffectView(effect: blurEffect)
        blurView?.frame = bounds
        blurView?.layer.cornerRadius = 30
        blurView?.clipsToBounds = true
        blurView?.alpha = 0.8
        if let blurView = blurView {
            addSubview(blurView)
        }
        
        label = UILabel()
        label?.textAlignment = .center
        label?.font = .systemFont(ofSize: 16, weight: .bold)
        label?.textColor = .systemGreen
        if let label = label {
            addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: centerXAnchor),
                label.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
        }
        
        canShowCallout = false
    }
    
    func configure(with cluster: MKClusterAnnotation) {
        blurView?.frame = bounds
        let count = cluster.memberAnnotations.count
        label?.text = "\(count)"
        canShowCallout = false
    }
}

// MARK: - Google Hotel Card

struct GoogleHotelCard: View {
    let hotel: GoogleHotelProperty
    let onCardTap: () -> Void
    @State private var currentImageIndex = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Image Carousel Section
            if let images = hotel.images, !images.isEmpty {
                TabView(selection: $currentImageIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        AsyncImage(url: URL(string: image.original ?? image.thumbnail ?? "")) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .overlay(
                                        ProgressView()
                                            .scaleEffect(0.8)
                                    )
                            case .success(let img):
                                img
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                placeholderImage
                            @unknown default:
                                placeholderImage
                            }
                        }
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(height: 200)
                .cornerRadius(12)
            } else {
                // Placeholder when no images
                placeholderImage
                    .frame(height: 200)
                    .cornerRadius(12)
            }
            
            // Hotel Info Section
            VStack(alignment: .leading, spacing: 8) {
                // Hotel Name and Rating
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(hotel.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .lineLimit(2)
                        
                        if let rating = hotel.rating {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                                
                                Text(String(format: "%.1f", rating))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                if let reviews = hotel.reviews {
                                    Text("(\(reviews))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Price
                    if let price = hotel.pricePerNight {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(price.formattedPrice)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            Text("per night")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Location and Hotel Class
                HStack(spacing: 8) {
                    if let city = hotel.city {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(city)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if let hotelClass = hotel.hotelClass {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(hotelClass)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .onTapGesture {
            onCardTap()
        }
    }
    
    private var placeholderImage: some View {
        LinearGradient(
            colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            VStack {
                Image(systemName: "building.2.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.3))
            }
        )
    }
}

// MARK: - Google Hotel Detail Sheet

struct GoogleHotelDetailSheet: View {
    let hotel: GoogleHotelProperty
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Images
                    if let images = hotel.images, !images.isEmpty {
                        TabView {
                            ForEach(images.indices, id: \.self) { index in
                                if let imageURL = images[index].original ?? images[index].thumbnail {
                                    AsyncImage(url: URL(string: imageURL)) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                        default:
                                            Color.gray
                                        }
                                    }
                                }
                            }
                        }
                        .frame(height: 300)
                        .tabViewStyle(.page)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        // Hotel Name
                        Text(hotel.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        // Rating & Reviews
                        if let rating = hotel.rating {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(String(format: "%.1f", rating))
                                    .fontWeight(.semibold)
                                if let reviews = hotel.reviews {
                                    Text("(\(reviews) reviews)")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Price
                        if let totalPrice = hotel.totalPrice {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Total Price")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text(totalPrice.formattedPrice)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                if let pricePerNight = hotel.pricePerNight {
                                    Text("\(pricePerNight.formattedPrice) per night")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                        
                        // Description
                        if let description = hotel.description {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("About")
                                    .font(.headline)
                                Text(description)
                                    .font(.body)
                            }
                        }
                        
                        // Amenities
                        if let amenities = hotel.amenities, !amenities.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Amenities")
                                    .font(.headline)
                                
                                ForEach(amenities.prefix(10), id: \.self) { amenity in
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.caption)
                                        Text(amenity)
                                            .font(.subheadline)
                                    }
                                }
                            }
                        }
                        
                        // Link
                        if let link = hotel.link {
                            Link(destination: URL(string: link)!) {
                                HStack {
                                    Image(systemName: "safari")
                                    Text("View on Website")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Hotel Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    HotelSearchView()
}
