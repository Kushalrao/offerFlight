//
//  ContentView.swift
//  offerFlight
//
//  Created by Kushal on 05/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            FlightSearchView()
                .tabItem {
                    Image(systemName: "airplane.departure")
                    Text("Flights")
                }
            
            HotelSearchView()
                .tabItem {
                    Image(systemName: "building.2")
                    Text("Hotels")
                }
            
            ActivitySearchView()
                .tabItem {
                    Image(systemName: "map.circle")
                    Text("Activities")
                }
            
            FlightTrackingView()
                .tabItem {
                    Image(systemName: "location.fill.viewfinder")
                    Text("Track Flight")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
}
