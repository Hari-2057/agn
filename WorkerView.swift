//
//  WorkerView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI
import SwiftData

struct WorkerView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var authManager: AuthenticationManager
    @Query(sort: \Attendance.date, order: .reverse) private var allAttendance: [Attendance]
    
    @State private var todayAttendance: Attendance?
    @State private var showCheckInSuccess = false
    @State private var showCheckOutSuccess = false
    
    var workerAttendance: [Attendance] {
        guard let currentUser = authManager.currentUser else { return [] }
        return allAttendance.filter { $0.workerUsername == currentUser.username }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.95, green: 0.88, blue: 0.55).opacity(0.2),
                        Color(red: 0.85, green: 0.70, blue: 0.35).opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Welcome Section
                    VStack(spacing: 8) {
                        Text("Welcome, \(authManager.currentUser?.name ?? "Worker")")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Today: \(formattedToday)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.ultraThinMaterial)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Attendance Actions
                    VStack(spacing: 15) {
                        if let today = todayAttendance {
                            if today.isCheckedIn && !today.isCheckedOut {
                                // Checked in, can check out
                                Button(action: checkOut) {
                                    HStack {
                                        Image(systemName: "arrow.right.circle.fill")
                                            .font(.title2)
                                        Text("Check Out")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.red)
                                    .cornerRadius(12)
                                }
                                
                                if let checkInTime = today.checkInTime {
                                    Text("Checked in at: \(formatTime(checkInTime))")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            } else if today.isCheckedOut {
                                // Already checked out
                                VStack(spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.green)
                                    
                                    Text("Attendance Complete")
                                        .font(.headline)
                                    
                                    if let checkIn = today.checkInTime, let checkOut = today.checkOutTime {
                                        VStack(spacing: 4) {
                                            Text("Check In: \(formatTime(checkIn))")
                                            Text("Check Out: \(formatTime(checkOut))")
                                        }
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(.ultraThinMaterial)
                                .cornerRadius(12)
                            }
                        } else {
                            // Not checked in yet
                            Button(action: checkIn) {
                                HStack {
                                    Image(systemName: "arrow.left.circle.fill")
                                        .font(.title2)
                                    Text("Check In")
                                        .font(.headline)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.85, green: 0.70, blue: 0.35),
                                            Color(red: 0.75, green: 0.60, blue: 0.25)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Attendance History
                    if !workerAttendance.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Your Attendance History")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            List {
                                ForEach(workerAttendance.prefix(10)) { attendance in
                                    AttendanceRowView(attendance: attendance)
                                }
                            }
                            .listStyle(.plain)
                            .scrollContentBackground(.hidden)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("Worker Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        authManager.logout()
                    }
                }
            }
            .onAppear {
                loadTodayAttendance()
            }
            .alert("Checked In Successfully!", isPresented: $showCheckInSuccess) {
                Button("OK", role: .cancel) { }
            }
            .alert("Checked Out Successfully!", isPresented: $showCheckOutSuccess) {
                Button("OK", role: .cancel) { }
            }
        }
    }
    
    private var formattedToday: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: Date())
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func loadTodayAttendance() {
        guard let currentUser = authManager.currentUser else { return }
        
        let username = currentUser.username
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        
        let descriptor = FetchDescriptor<Attendance>(
            predicate: #Predicate<Attendance> { attendance in
                attendance.workerUsername == username
            }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            // Filter by date in Swift since predicate date comparisons are complex
            todayAttendance = results.first { attendance in
                attendance.date >= today && attendance.date < tomorrow
            }
        } catch {
            print("Error loading today's attendance: \(error)")
        }
    }
    
    private func checkIn() {
        guard let currentUser = authManager.currentUser else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let attendance = Attendance(
            workerUsername: currentUser.username,
            workerName: currentUser.name,
            date: today,
            checkInTime: Date(),
            checkOutTime: nil
        )
        
        modelContext.insert(attendance)
        
        do {
            try modelContext.save()
            todayAttendance = attendance
            showCheckInSuccess = true
        } catch {
            print("Error saving check-in: \(error)")
        }
    }
    
    private func checkOut() {
        guard let _ = todayAttendance else { return }
        
        todayAttendance?.checkOutTime = Date()
        
        do {
            try modelContext.save()
            showCheckOutSuccess = true
            loadTodayAttendance()
        } catch {
            print("Error saving check-out: \(error)")
        }
    }
}

struct AttendanceRowView: View {
    let attendance: Attendance
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(attendance.formattedDate)
                    .font(.headline)
                
                if let checkIn = attendance.checkInTime {
                    Text("In: \(formatTime(checkIn))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                if let checkOut = attendance.checkOutTime {
                    Text("Out: \(formatTime(checkOut))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if attendance.isCheckedIn {
                    Text("Status: Checked In")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            if attendance.isCheckedOut {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else if attendance.isCheckedIn {
                Image(systemName: "clock.fill")
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

