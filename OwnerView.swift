//
//  OwnerView.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import SwiftUI
import SwiftData

struct OwnerView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var authManager: AuthenticationManager
    @Query(sort: \Attendance.date, order: .reverse) private var allAttendance: [Attendance]
    
    @State private var selectedDate = Date()
    @State private var selectedWorker: String? = nil
    
    var workers: [String] {
        Array(Set(allAttendance.map { $0.workerUsername })).sorted()
    }
    
    var filteredAttendance: [Attendance] {
        var filtered = allAttendance
        
        if let worker = selectedWorker {
            filtered = filtered.filter { $0.workerUsername == worker }
        }
        
        let calendar = Calendar.current
        let selectedDay = calendar.startOfDay(for: selectedDate)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: selectedDay)!
        
        return filtered.filter { attendance in
            attendance.date >= selectedDay && attendance.date < nextDay
        }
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
                    // Filters
                    VStack(spacing: 15) {
                        // Date Picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select Date")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        
                        // Worker Filter
                        if !workers.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Filter by Worker")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        Button(action: { selectedWorker = nil }) {
                                            Text("All Workers")
                                                .font(.caption)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(selectedWorker == nil ? Color.blue : Color.gray.opacity(0.3))
                                                .foregroundColor(selectedWorker == nil ? .white : .primary)
                                                .cornerRadius(8)
                                        }
                                        
                                        ForEach(workers, id: \.self) { worker in
                                            Button(action: { selectedWorker = worker }) {
                                                Text(worker)
                                                    .font(.caption)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 6)
                                                    .background(selectedWorker == worker ? Color.blue : Color.gray.opacity(0.3))
                                                    .foregroundColor(selectedWorker == worker ? .white : .primary)
                                                    .cornerRadius(8)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Statistics
                    if !filteredAttendance.isEmpty {
                        HStack(spacing: 15) {
                            StatCard(
                                title: "Total",
                                value: "\(filteredAttendance.count)",
                                color: .blue
                            )
                            
                            StatCard(
                                title: "Present",
                                value: "\(filteredAttendance.filter { $0.isCheckedIn }.count)",
                                color: .green
                            )
                            
                            StatCard(
                                title: "Complete",
                                value: "\(filteredAttendance.filter { $0.isCheckedOut }.count)",
                                color: .purple
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // Attendance List
                    if filteredAttendance.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            Image(systemName: "calendar.badge.exclamationmark")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary)
                            Text("No attendance records found")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    } else {
                        List {
                            ForEach(filteredAttendance) { attendance in
                                OwnerAttendanceRowView(attendance: attendance)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Owner Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        authManager.logout()
                    }
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

struct OwnerAttendanceRowView: View {
    let attendance: Attendance
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(attendance.workerName)
                    .font(.headline)
                
                Text(attendance.formattedDate)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 15) {
                    if let checkIn = attendance.checkInTime {
                        Label(formatTime(checkIn), systemImage: "arrow.right.circle")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    if let checkOut = attendance.checkOutTime {
                        Label(formatTime(checkOut), systemImage: "arrow.left.circle")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Spacer()
            
            VStack {
                if attendance.isCheckedOut {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title3)
                } else if attendance.isCheckedIn {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.orange)
                        .font(.title3)
                } else {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                }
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

