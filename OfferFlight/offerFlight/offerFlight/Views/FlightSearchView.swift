//
//  FlightSearchView.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import SwiftUI

struct FlightSearchView: View {
    @StateObject private var apiService = AmadeusAPIService.shared
    @State private var searchParameters = FlightSearchParameters()
    @State private var showingAirportPicker = false
    @State private var selectedAirportType: AirportType = .origin
    @State private var navigateToResults = false
    
    enum AirportType {
        case origin, destination
    }
    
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
            .navigationTitle("Cheapest Flight Dates")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAirportPicker) {
                AirportPickerView(
                    selectedAirport: selectedAirportType == .origin ? $searchParameters.origin : $searchParameters.destination
                )
            }
            .background(
                NavigationLink(destination: FlightResultsView(searchParameters: searchParameters), isActive: $navigateToResults) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 48))
                .foregroundColor(.blue)
            
            Text("Find the cheapest flight dates")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text("Search for the best deals across different dates")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }
    
    // MARK: - Search Form
    
    private var searchForm: some View {
        VStack(spacing: 16) {
            // Origin and Destination
            HStack(spacing: 12) {
                airportField(
                    title: "From",
                    value: $searchParameters.origin,
                    placeholder: "MAD",
                    type: .origin
                )
                
                Button(action: {
                    let temp = searchParameters.origin
                    searchParameters.origin = searchParameters.destination
                    searchParameters.destination = temp
                }) {
                    Image(systemName: "arrow.up.arrow.down")
                        .foregroundColor(.blue)
                        .font(.title2)
                }
                .frame(width: 44, height: 44)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
                
                airportField(
                    title: "To",
                    value: $searchParameters.destination,
                    placeholder: "MUC",
                    type: .destination
                )
            }
            
            // Departure Date
            VStack(alignment: .leading, spacing: 8) {
                Text("Departure Date")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                TextField("YYYY-MM-DD or range (2025-10-01,2025-10-31)", text: $searchParameters.departureDate)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            // Trip Type
            VStack(alignment: .leading, spacing: 8) {
                Text("Trip Type")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Picker("Trip Type", selection: $searchParameters.oneWay) {
                    Text("Round Trip").tag(false)
                    Text("One Way").tag(true)
                }
                .pickerStyle(SegmentedPickerStyle())
            }
            
            // Return Date (only for round trip)
            if !searchParameters.oneWay {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Return Date")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    TextField("YYYY-MM-DD", text: $searchParameters.returnDate)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
            }
            
            // Filters
            VStack(alignment: .leading, spacing: 12) {
                Text("Filters")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Toggle("Direct flights only", isOn: $searchParameters.nonStop)
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Max Price (€)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    TextField("200", value: $searchParameters.maxPrice, format: .number)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                }
            }
            
            // Travel Class and Currency
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Travel Class")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Picker("Travel Class", selection: $searchParameters.travelClass) {
                        Text("Any").tag("")
                        Text("Economy").tag("ECONOMY")
                        Text("Premium Economy").tag("PREMIUM_ECONOMY")
                        Text("Business").tag("BUSINESS")
                        Text("First").tag("FIRST")
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Currency")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Picker("Currency", selection: $searchParameters.currencyCode) {
                        Text("USD").tag("USD")
                        Text("EUR").tag("EUR")
                        Text("GBP").tag("GBP")
                        Text("CAD").tag("CAD")
                        Text("AUD").tag("AUD")
                        Text("JPY").tag("JPY")
                    }
                    .pickerStyle(MenuPickerStyle())
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Airport Field
    
    private func airportField(title: String, value: Binding<String>, placeholder: String, type: AirportType) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack {
                TextField(placeholder, text: value)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.allCharacters)
                    .disableAutocorrection(true)
                    .onSubmit {
                        // Convert to uppercase when submitted
                        value.wrappedValue = value.wrappedValue.uppercased()
                    }
                
                Button(action: {
                    selectedAirportType = type
                    showingAirportPicker = true
                }) {
                    Image(systemName: "list.bullet")
                        .foregroundColor(.blue)
                        .font(.title3)
                }
                .frame(width: 44, height: 44)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
            }
            
            // Show airport name if it's in our popular airports list
            if !value.wrappedValue.isEmpty,
               let airportName = AmadeusAPIService.popularAirports[value.wrappedValue] {
                Text(airportName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Show suggestions for partial matches
            if !value.wrappedValue.isEmpty && value.wrappedValue.count >= 2 {
                airportSuggestions(for: value.wrappedValue)
            }
        }
    }
    
    // MARK: - Airport Suggestions
    
    private func airportSuggestions(for query: String) -> some View {
        let suggestions = AmadeusAPIService.popularAirports
            .filter { code, name in
                code.localizedCaseInsensitiveContains(query) ||
                name.localizedCaseInsensitiveContains(query)
            }
            .prefix(3)
            .map { ($0.key, $0.value) }
        
        if !suggestions.isEmpty {
            return AnyView(
                VStack(alignment: .leading, spacing: 4) {
                    Text("Suggestions:")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    ForEach(suggestions, id: \.0) { code, name in
                        Button(action: {
                            if selectedAirportType == .origin {
                                searchParameters.origin = code
                            } else {
                                searchParameters.destination = code
                            }
                        }) {
                            HStack {
                                Text(code)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.blue)
                                
                                Text(name)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.top, 4)
            )
        } else {
            return AnyView(EmptyView())
        }
    }
    
    // MARK: - Search Button
    
    private var searchButton: some View {
        Button(action: performSearch) {
            HStack {
                Image(systemName: "magnifyingglass")
                Text("Search Flights")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(searchParameters.isValid ? Color.blue : Color.gray)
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

// MARK: - Flight Results View

struct FlightResultsView: View {
    let searchParameters: FlightSearchParameters
    @StateObject private var apiService = AmadeusAPIService.shared
    @State private var searchResults: FlightOffersResponse?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if isLoading {
                    VStack(spacing: 24) {
                        Spacer()
                        
                        ProgressView()
                            .scaleEffect(2.0)
                            .padding(.bottom, 16)
                        
                        Text("Searching for flights...")
                            .font(.title3)
                            .fontWeight(.medium)
                        
                        Text("Finding the best deals for you")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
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
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    .padding()
                } else if let results = searchResults {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Flight Offers")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Text("\(results.data.count) results")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                        
                        LazyVStack(spacing: 12) {
                            ForEach(results.data) { flightOffer in
                                FlightDateCard(flightOffer: flightOffer, dictionaries: results.dictionaries)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
        }
        .navigationTitle("Search Results")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await performSearch()
        }
    }
    
    private func performSearch() async {
        do {
            let results = try await apiService.searchFlightOffers(parameters: searchParameters)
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

// MARK: - Airport Picker View

struct AirportPickerView: View {
    @Binding var selectedAirport: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var filteredAirports: [(String, String)] {
        let airports = AmadeusAPIService.popularAirports.sorted { $0.value < $1.value }
        
        if searchText.isEmpty {
            return airports.map { ($0.key, $0.value) }
        } else {
            return airports.filter { 
                $0.key.localizedCaseInsensitiveContains(searchText) ||
                $0.value.localizedCaseInsensitiveContains(searchText)
            }.map { ($0.key, $0.value) }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $searchText)
                
                List(filteredAirports, id: \.0) { code, name in
                    Button(action: {
                        selectedAirport = code
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(code)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text(name)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if selectedAirport == code {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Select Airport")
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

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search airports...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

#Preview {
    FlightSearchView()
}
