//
//  EventsListView.swift
//  NextDate
//
//  Home screen with events list
//

import SwiftUI
import SwiftData

struct EventsListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var dataStore = DataStore.shared
    
    @State private var searchText = ""
    @State private var events: [Event] = []
    @State private var showRegionSheet = false
    @State private var animationTrigger: Int = 0
    
    private var filteredEvents: [Event] {
        if searchText.isEmpty {
            return events
        } else {
            return events.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text("NextDate")
                                .font(.system(size: 38, weight: .bold))
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("Never miss what matters")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(AppColors.secondaryText)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                        .appearOnce(delay: 0.0)
                        
                        // Filter Pills
                        HStack(spacing: 12) {
                            FilterPill(
                                text: dataStore.selectedRegion.displayName,
                                isActive: false
                            ) {
                                showRegionSheet = true
                            }
                            
                            FilterPill(
                                icon: "calendar",
                                text: "Days Off",
                                isActive: dataStore.showDaysOffOnly
                            ) {
                                dataStore.showDaysOffOnly.toggle()
                                animationTrigger += 1
                                loadEvents()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                        
                        // Search Bar
                        SearchBar(
                            text: $searchText,
                            placeholder: "Search events..."
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                        
                        // Section Header
                        HStack {
                            Text("Upcoming Observances")
                                .font(.system(size: 23, weight: .bold))
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                            
                            Text("\(filteredEvents.count) events")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AppColors.secondaryText)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                        
                        // Events List
                        LazyVStack(spacing: 16) {
                            ForEach(Array(filteredEvents.enumerated()), id: \.element.id) { index, event in
                                let triggerKey = "\(event.id)-\(animationTrigger)"
                                NavigationLink(destination: EventDetailView(event: event)) {
                                    EventCard(
                                        event: event,
                                        onBellTap: {
                                            toggleNotification(for: event)
                                        },
                                        index: index,
                                        animationKey: triggerKey
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .sheet(isPresented: $showRegionSheet) {
                RegionSelectionSheet(selectedRegion: $dataStore.selectedRegion)
                    .onDisappear {
                        loadEvents()
                    }
            }
            .onChange(of: dataStore.selectedRegion) { _, _ in
                animationTrigger += 1
                loadEvents()
            }
            .onChange(of: dataStore.eventsReloadTrigger) { _, _ in
                animationTrigger += 1
                loadEvents()
            }
            .onChange(of: dataStore.launchAnimationTrigger) { _, _ in
                animationTrigger += 1
            }
            .onAppear {
                dataStore.setupModelContainer(modelContext.container)
                loadEvents()
            }
        }
    }
    
    private func loadEvents() {
        events = dataStore.fetchEvents()
    }
    
    private func toggleNotification(for event: Event) {
        // If trying to enable notifications, check/request permission first
        if !event.notificationEnabled {
            NotificationManager.shared.requestPermissionIfNeeded { granted in
                if granted {
                    self.performToggle(for: event)
                }
                // If not granted, do nothing - bell stays off
            }
        } else {
            // Turning off - just toggle
            performToggle(for: event)
        }
    }
    
    private func performToggle(for event: Event) {
        dataStore.toggleNotification(for: event)
        loadEvents()
    }
}

#Preview {
    EventsListView()
        .modelContainer(for: [Event.self, Plan.self], inMemory: true)
}
