//
//  NotificationManager.swift
//  NextDate
//
//  Handles notification permissions and scheduling
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private let notificationPermissionAskedKey = "notificationPermissionAsked"
    
    private init() {}
    
    // Check if permission has been asked before
    var hasAskedForPermission: Bool {
        get { UserDefaults.standard.bool(forKey: notificationPermissionAskedKey) }
        set { UserDefaults.standard.set(newValue, forKey: notificationPermissionAskedKey) }
    }
    
    // Check current authorization status
    func getAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }
    
    // Request notification permission
    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                self.hasAskedForPermission = true
                completion(granted)
            }
        }
    }
    
    // Request permission if not already asked
    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        // If already asked before, don't ask again - just return current status
        if hasAskedForPermission {
            getAuthorizationStatus { status in
                completion(status == .authorized)
            }
            return
        }
        
        // First time asking - request permission
        requestPermission { granted in
            completion(granted)
        }
    }
    
    // Schedule a notification for an event
    func scheduleNotification(for event: Event, id: String) {
        guard let eventDate = event.nextOccurrence else { return }
        
        // Schedule notification for the day before at 9 AM
        let calendar = Calendar.current
        guard let notificationDate = calendar.date(byAdding: .day, value: -1, to: eventDate) else { return }
        
        var dateComponents = calendar.dateComponents([.year, .month, .day], from: notificationDate)
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = "Upcoming: \(event.name)"
        content.body = "\(event.name) is happening tomorrow!"
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    // Remove notification for an event
    func removeNotification(for eventId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [eventId])
    }
}
