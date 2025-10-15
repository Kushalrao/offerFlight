//
//  ActivitySearchView.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import SwiftUI
import WebKit
import MapKit

// MARK: - Activity Category

enum ActivityCategory: String, CaseIterable {
    case all = "All"
    case museums = "Museums"
    case tours = "Tours"
    case food = "Food"
    case passes = "Passes"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .museums: return "building.columns"
        case .tours: return "map"
        case .food: return "fork.knife"
        case .passes: return "ticket"
        }
    }
    
    var keywords: [String] {
        switch self {
        case .all: return []
        case .museums: return ["museum", "gallery", "exhibition", "art", "history", "cultural"]
        case .tours: return ["tour", "walking", "guided", "sightseeing", "explore", "visit"]
        case .food: return ["food", "restaurant", "dining", "cuisine", "cooking", "tasting", "culinary"]
        case .passes: return ["pass", "ticket", "entry", "access", "admission", "skip"]
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .all: return [.orange, .yellow]
        case .museums: return [.blue, .green]
        case .tours: return [.green, .yellow]
        case .food: return [.purple, .pink]
        case .passes: return [.yellow, .orange]
        }
    }
}

struct ActivitySearchView: View {
    @StateObject private var apiService = ActivityAPIService.shared
    @State private var searchParameters = ActivitySearchParameters()
    @State private var showingCityPicker = false
    @State private var selectedCity = ""
    @State private var navigateToResults = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    searchForm
                    searchButton
                }
                .padding()
            }
            .navigationTitle("Tours & Activities")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingCityPicker) {
                ActivityCityPickerView(selectedCity: $selectedCity, onCitySelected: { city in
                    if let coordinates = ActivitySearchParameters.popularCities[city] {
                        searchParameters.latitude = coordinates.lat
                        searchParameters.longitude = coordinates.lon
                        selectedCity = city
                    }
                })
            }
            .background(
                NavigationLink(destination: ActivityResultsView(searchParameters: searchParameters, cityName: selectedCity), isActive: $navigateToResults) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "map.circle")
                .font(.system(size: 48))
                .foregroundColor(.green)
            
            Text("Discover amazing activities")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text("Find tours, attractions, and experiences near you")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }
    
    // MARK: - Search Form
    
    private var searchForm: some View {
        VStack(spacing: 16) {
            // City Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Location")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Button(action: {
                    showingCityPicker = true
                }) {
                    HStack {
                        Text(selectedCity.isEmpty ? "Select a city" : selectedCity)
                            .foregroundColor(selectedCity.isEmpty ? .secondary : .primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Image(systemName: "chevron.down")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Manual Coordinates
            VStack(alignment: .leading, spacing: 8) {
                Text("Or enter coordinates manually")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Latitude")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextField("40.4168", value: $searchParameters.latitude, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Longitude")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextField("-3.7038", value: $searchParameters.longitude, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                }
            }
            
            // Search Radius
            VStack(alignment: .leading, spacing: 8) {
                Text("Search Radius")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack {
                    Text("\(searchParameters.radius) km")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Slider(value: Binding(
                        get: { Double(searchParameters.radius) },
                        set: { searchParameters.radius = Int($0) }
                    ), in: 1...20, step: 1)
                    .frame(width: 200)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Search Button
    
    private var searchButton: some View {
        Button(action: performSearch) {
            HStack {
                Image(systemName: "magnifyingglass")
                Text("Find Activities")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(searchParameters.isValid ? Color.green : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!searchParameters.isValid)
    }
    
    // MARK: - Search Function
    
    private func performSearch() {
        navigateToResults = true
    }
}

// MARK: - Activity Results View

struct ActivityResultsView: View {
    let searchParameters: ActivitySearchParameters
    let cityName: String
    @StateObject private var apiService = ActivityAPIService.shared
    @State private var searchResults: ActivitiesResponse?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var region: MKCoordinateRegion
    @State private var sheetOffset: CGFloat = 400 // Starting position (half-screen)
    @State private var lastOffset: CGFloat = 400
    @State private var selectedActivity: Activity?
    @State private var showingActivityDetail = false
    @State private var showingImageGallery = false
    @State private var selectedImages: [String] = []
    @State private var selectedCategory: ActivityCategory = .all
    @State private var filteredResults: [Activity] = []
    
    init(searchParameters: ActivitySearchParameters, cityName: String) {
        self.searchParameters = searchParameters
        self.cityName = cityName
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: searchParameters.latitude, longitude: searchParameters.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
            // Map View
            if let results = searchResults, !isLoading {
                ActivityMapView(activities: results.data, region: $region) { activity in
                    selectedActivity = activity
                    showingActivityDetail = true
                }
                .edgesIgnoringSafeArea(.all)
            } else {
                // Loading or Error State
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
                            
                            Text("Searching for activities...")
                                .font(.headline)
                            
                            Text("Finding amazing things to do")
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
                        } else if let results = searchResults {
                            // Header
                            HStack {
                                Text("Activities in \(cityName)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                
                                Spacer()
                                
                                Text("\(results.data.count)")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 8)
                            
                            // Category Filters
                            CategoryFilterView(selectedCategory: $selectedCategory, filteredResults: $filteredResults, allResults: results.data)
                                .padding(.horizontal)
                                .padding(.bottom, 12)
                        
                        // Activities List
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredResults.isEmpty ? results.data : filteredResults) { activity in
                                    ActivityCard(
                                        activity: activity,
                                        onCardTap: {
                                            selectedActivity = activity
                                            showingActivityDetail = true
                                        }
                                    )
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
                .offset(y: max(80, sheetOffset)) // Minimum 80 (almost full screen), maximum is screen height
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let newOffset = lastOffset + value.translation.height
                            // Constrain between 80 (almost full) and geometry.size.height - 100 (small peek)
                            sheetOffset = min(max(80, newOffset), geometry.size.height - 150)
                        }
                        .onEnded { value in
                            lastOffset = sheetOffset
                            
                            // Snap to positions
                            let screenHeight = geometry.size.height
                            let third = screenHeight / 3
                            
                            if sheetOffset < third {
                                // Snap to almost full screen
                                withAnimation(.spring()) {
                                    sheetOffset = 80
                                    lastOffset = 80
                                }
                            } else if sheetOffset < third * 2 {
                                // Snap to half screen
                                withAnimation(.spring()) {
                                    sheetOffset = screenHeight / 2
                                    lastOffset = screenHeight / 2
                                }
                            } else {
                                // Snap to small peek
                                withAnimation(.spring()) {
                                    sheetOffset = screenHeight - 150
                                    lastOffset = screenHeight - 150
                                }
                            }
                        }
                )
            }
        }
        .navigationTitle("Search Results")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await performSearch()
        }
        .sheet(isPresented: $showingActivityDetail) {
            if let activity = selectedActivity {
                ActivityDetailSheet(activity: activity, onImageTap: { images in
                    selectedImages = images
                    showingImageGallery = true
                })
            }
        }
        .sheet(isPresented: $showingImageGallery) {
            ImageGalleryView(images: selectedImages)
        }
    }
    
    private func performSearch() async {
        do {
            let results = try await apiService.searchActivities(parameters: searchParameters)
            await MainActor.run {
                self.searchResults = results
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

// MARK: - Activity Map View

struct ActivityMapView: UIViewRepresentable {
    let activities: [Activity]
    @Binding var region: MKCoordinateRegion
    let onActivitySelected: (Activity) -> Void
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = false
        mapView.setRegion(region, animated: false)
        
        // Register custom annotation views with clustering
        mapView.register(ActivityPillAnnotationView.self, forAnnotationViewWithReuseIdentifier: "ActivityPill")
        mapView.register(ActivityClusterAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier)
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Only update if activities have changed
        let currentAnnotations = mapView.annotations.compactMap { $0 as? ActivityAnnotation }
        let currentActivityIds = Set(currentAnnotations.map { $0.activity.id })
        let newActivityIds = Set(activities.map { $0.id })
        
        if currentActivityIds != newActivityIds {
            // Remove old annotations
            mapView.removeAnnotations(currentAnnotations)
            
            // Add new annotations
            let annotations = activities.map { ActivityAnnotation(activity: $0) }
            print("🗺️ Adding \(annotations.count) activity annotations to map")
            mapView.addAnnotations(annotations)
        }
        
        // Update region if needed
        if mapView.region.center.latitude != region.center.latitude ||
           mapView.region.center.longitude != region.center.longitude {
            mapView.setRegion(region, animated: true)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        let parent: ActivityMapView
        
        init(_ parent: ActivityMapView) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            parent.region = mapView.region
            
            // Force clustering update when region changes
            DispatchQueue.main.async {
                mapView.setNeedsDisplay()
            }
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let cluster = annotation as? MKClusterAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier, for: cluster) as! ActivityClusterAnnotationView
                view.configure(with: cluster)
                return view
            } else if let activityAnnotation = annotation as? ActivityAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: "ActivityPill", for: activityAnnotation) as! ActivityPillAnnotationView
                view.configure(with: activityAnnotation.activity)
                view.onTap = { [weak self] in
                    self?.parent.onActivitySelected(activityAnnotation.activity)
                }
                return view
            }
            
            return nil
        }
    }
}

// MARK: - Activity Annotation

class ActivityAnnotation: NSObject, MKAnnotation {
    let activity: Activity
    var coordinate: CLLocationCoordinate2D
    var title: String?
    var subtitle: String?
    
    init(activity: Activity) {
        self.activity = activity
        self.coordinate = CLLocationCoordinate2D(
            latitude: activity.geoCode.latitude,
            longitude: activity.geoCode.longitude
        )
        self.title = activity.name
        
        if let price = activity.price {
            self.subtitle = price.formattedPrice
        }
        
        super.init()
    }
}

// MARK: - Activity Pill Annotation View

class ActivityPillAnnotationView: MKAnnotationView {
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
        // Set frame and appearance
        frame = CGRect(x: 0, y: 0, width: 100, height: 40)
        centerOffset = CGPoint(x: 0, y: -20)
        
        // Enable clustering
        clusteringIdentifier = "activityCluster"
        
        // Set transparent background
        backgroundColor = .clear
        layer.cornerRadius = 20
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 4
        
        // Create blur view once and reuse
        let blurEffect = UIBlurEffect(style: .dark)
        blurView = UIVisualEffectView(effect: blurEffect)
        blurView?.frame = bounds
        blurView?.layer.cornerRadius = 20
        blurView?.clipsToBounds = true
        blurView?.alpha = 0.7
        if let blurView = blurView {
            addSubview(blurView)
        }
        
        // Create label once and reuse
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
        
        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(pillTapped))
        addGestureRecognizer(tapGesture)
        
        canShowCallout = false
    }
    
    func configure(with activity: Activity) {
        // Ensure clustering is enabled
        clusteringIdentifier = "activityCluster"
        
        // Update blur view frame if needed
        blurView?.frame = bounds
        
        // Set text based on available data
        var text = ""
        if let rating = activity.rating, !rating.isEmpty {
            text += "⭐ \(rating)\n"
        }
        if let price = activity.price {
            // Replace EUR with € symbol
            let currencySymbol = price.currencyCode == "EUR" ? "€" : price.currencyCode
            text += "\(currencySymbol) \(price.amount)"
        }
        
        if text.isEmpty {
            text = "Activity"
        }
        
        label?.text = text
    }
    
    @objc private func pillTapped() {
        onTap?()
    }
}

// MARK: - Activity Cluster Annotation View

class ActivityClusterAnnotationView: MKAnnotationView {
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
        // Set frame and appearance
        frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        centerOffset = CGPoint(x: 0, y: -30)
        
        // Set transparent background
        backgroundColor = .clear
        layer.cornerRadius = 30
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 4
        
        // Create blur view once and reuse
        let blurEffect = UIBlurEffect(style: .dark)
        blurView = UIVisualEffectView(effect: blurEffect)
        blurView?.frame = bounds
        blurView?.layer.cornerRadius = 30
        blurView?.clipsToBounds = true
        blurView?.alpha = 0.8
        if let blurView = blurView {
            addSubview(blurView)
        }
        
        // Create label once and reuse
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
        // Update blur view frame if needed
        blurView?.frame = bounds
        
        // Set count text
        let count = cluster.memberAnnotations.count
        label?.text = "\(count)"
        
        // Ensure proper clustering behavior
        canShowCallout = false
    }
}

// MARK: - Activity City Picker View

struct ActivityCityPickerView: View {
    @Binding var selectedCity: String
    let onCitySelected: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var filteredCities: [String] {
        let cities = Array(ActivitySearchParameters.popularCities.keys).sorted()
        
        if searchText.isEmpty {
            return cities
        } else {
            return cities.filter { 
                $0.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $searchText)
                
                List(filteredCities, id: \.self) { city in
                    Button(action: {
                        selectedCity = city
                        onCitySelected(city)
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(city)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                if let coordinates = ActivitySearchParameters.popularCities[city] {
                                    Text("Lat: \(coordinates.lat, specifier: "%.4f"), Lon: \(coordinates.lon, specifier: "%.4f")")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            if selectedCity == city {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Select City")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Activity Card

struct ActivityCard: View {
    let activity: Activity
    let onCardTap: () -> Void
    @State private var currentImageIndex = 0
    @State private var showingImageGallery = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Image Carousel Section
            if let pictures = activity.pictures, !pictures.isEmpty {
                VStack(spacing: 8) {
                        // Main Image
                        TabView(selection: $currentImageIndex) {
                            ForEach(Array(pictures.enumerated()), id: \.offset) { index, imageURL in
                                AsyncImage(url: URL(string: imageURL)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                        .overlay(
                                            ProgressView()
                                                .scaleEffect(0.8)
                                        )
                                }
                                .frame(height: 200)
                                .clipped()
                                .cornerRadius(12)
                                .tag(index)
                                .onTapGesture {
                                    showingImageGallery = true
                                }
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                        .frame(height: 200)
                        .cornerRadius(12)
                }
            } else {
                // Placeholder when no images
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 200)
                    .cornerRadius(12)
                    .overlay(
                        VStack {
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            Text("No images available")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    )
            }
            
            // Activity Info Section
            VStack(alignment: .leading, spacing: 8) {
                // Title and Rating
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(activity.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .lineLimit(2)
                        
                        if let rating = activity.rating, !rating.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                                
                                Text(rating)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    if let price = activity.price {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("From")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(price.formattedPrice)
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                    }
                }
                
                // Description
                if let shortDescription = activity.shortDescription {
                    Text(shortDescription)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                } else if let description = activity.description {
                    Text(description.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
                
                    // Duration
                    if let duration = activity.minimumDuration, !duration.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .foregroundColor(.blue)
                                .font(.caption)
                            
                            Text("Duration: \(duration)")
                                .font(.caption)
                                .foregroundColor(.secondary)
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
            // Show detailed activity info in bottom sheet
            onCardTap()
        }
        .sheet(isPresented: $showingImageGallery) {
            if let pictures = activity.pictures {
                ImageGalleryView(images: pictures)
            }
        }
    }
}

// MARK: - Activity Detail Sheet

struct ActivityDetailSheet: View {
    let activity: Activity
    let onImageTap: ([String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var currentImageIndex = 0
    @State private var detailedActivity: Activity?
    @State private var isLoadingDetails = false
    @StateObject private var apiService = ActivityAPIService.shared
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Loading indicator for detailed info
                    if isLoadingDetails {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Loading detailed information...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    }
                    
                    // Image Carousel
                    if let pictures = (detailedActivity?.pictures ?? activity.pictures), !pictures.isEmpty {
                        VStack(spacing: 8) {
                            TabView(selection: $currentImageIndex) {
                                ForEach(Array(pictures.enumerated()), id: \.offset) { index, imageURL in
                                    AsyncImage(url: URL(string: imageURL)) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        Rectangle()
                                            .fill(Color.gray.opacity(0.3))
                                            .overlay(
                                                ProgressView()
                                                    .scaleEffect(1.0)
                                            )
                                    }
                                    .frame(height: 250)
                                    .clipped()
                                    .cornerRadius(12)
                                    .tag(index)
                                    .onTapGesture {
                                        onImageTap(pictures)
                                    }
                                }
                            }
                            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                            .frame(height: 250)
                            .cornerRadius(12)
                            
                            if pictures.count > 1 {
                                HStack {
                                    Spacer()
                                    Text("\(currentImageIndex + 1) of \(pictures.count)")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(12)
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Activity Details
                    VStack(alignment: .leading, spacing: 16) {
                        // Title and Rating
                        HStack(alignment: .top, spacing: 12) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(detailedActivity?.name ?? activity.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                if let rating = detailedActivity?.rating ?? activity.rating, !rating.isEmpty {
                                    HStack(spacing: 6) {
                                        Image(systemName: "star.fill")
                                            .foregroundColor(.yellow)
                                            .font(.subheadline)
                                        
                                        Text(rating)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            
                            Spacer()
                            
                            if let price = detailedActivity?.price ?? activity.price {
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("From")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(price.formattedPrice)
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        
                        // Description - Show detailed description if available
                        if let detailedDescription = detailedActivity?.description, !detailedDescription.isEmpty {
                            Text(detailedDescription.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression))
                                .font(.body)
                                .foregroundColor(.secondary)
                                .lineLimit(nil)
                        } else if let shortDescription = detailedActivity?.shortDescription ?? activity.shortDescription {
                            Text(shortDescription)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .lineLimit(nil)
                        } else if let description = activity.description {
                            Text(description.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression))
                                .font(.body)
                                .foregroundColor(.secondary)
                                .lineLimit(nil)
                        }
                        
                        // Duration
                        if let duration = detailedActivity?.minimumDuration ?? activity.minimumDuration, !duration.isEmpty {
                            HStack(spacing: 8) {
                                Image(systemName: "clock")
                                    .foregroundColor(.blue)
                                    .font(.subheadline)
                                
                                Text("Duration: \(duration)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        // Book Now Button
                        if let bookingLink = detailedActivity?.bookingLink ?? activity.bookingLink, !bookingLink.isEmpty {
                            Button(action: {
                                if let url = URL(string: bookingLink) {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "link")
                                    Text("Book Now")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Activity Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await fetchDetailedActivity()
            }
        }
    }
    
    private func fetchDetailedActivity() async {
        isLoadingDetails = true
        
        do {
            let detailed = try await apiService.getActivity(activityId: activity.id)
            await MainActor.run {
                self.detailedActivity = detailed
                self.isLoadingDetails = false
            }
        } catch {
            print("❌ Failed to fetch detailed activity: \(error)")
            await MainActor.run {
                self.isLoadingDetails = false
            }
        }
    }
}

// MARK: - Image Gallery View

struct ImageGalleryView: View {
    let images: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex = 0
    
    var body: some View {
        ZStack {
            // Black background with blur
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // Image Gallery
            VStack {
                // Close button
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    .padding()
                }
                
                Spacer()
                
                // Image viewer
                TabView(selection: $currentIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, imageURL in
                        AsyncImage(url: URL(string: imageURL)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .overlay(
                                    ProgressView()
                                        .scaleEffect(1.5)
                                        .tint(.white)
                                )
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                Spacer()
                
                // Image counter
                if images.count > 1 {
                    Text("\(currentIndex + 1) of \(images.count)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(20)
                        .padding(.bottom)
                }
            }
        }
    }
}

// MARK: - In-App Browser View

struct InAppBrowserView: View {
    let url: String
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true
    
    var body: some View {
        NavigationView {
            ZStack {
                if let validURL = URL(string: url) {
                    WebView(url: validURL, isLoading: $isLoading)
                        .edgesIgnoringSafeArea(.bottom)
                    
                    if isLoading {
                        VStack {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Loading...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemBackground).opacity(0.9))
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 48))
                            .foregroundColor(.orange)
                        Text("Invalid URL")
                            .font(.headline)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let validURL = URL(string: url) {
                        Button(action: {
                            UIApplication.shared.open(validURL)
                        }) {
                            Image(systemName: "safari")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - WebView (UIViewRepresentable)

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        let parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
    }
}

// MARK: - Category Filter View

struct CategoryFilterView: View {
    @Binding var selectedCategory: ActivityCategory
    @Binding var filteredResults: [Activity]
    let allResults: [Activity]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ActivityCategory.allCases, id: \.self) { category in
                    CategoryFilterChip(
                        category: category,
                        isSelected: selectedCategory == category,
                        onTap: {
                            selectedCategory = category
                            filterActivities()
                        }
                    )
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    private func filterActivities() {
        if selectedCategory == .all {
            filteredResults = []
        } else {
            filteredResults = allResults.filter { activity in
                let searchText = "\(activity.name) \(activity.shortDescription ?? "") \(activity.description ?? "")".lowercased()
                return selectedCategory.keywords.contains { keyword in
                    searchText.contains(keyword.lowercased())
                }
            }
        }
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let category: ActivityCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // Large gradient icon
                Image(systemName: category.icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: category.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Text label
                Text(category.rawValue.uppercased())
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.primary)
            }
            .frame(width: 80, height: 80)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ActivitySearchView()
}
