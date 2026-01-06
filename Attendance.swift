//
//  Attendance.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class Attendance {
    var workerUsername: String
    var workerName: String
    var date: Date
    var checkInTime: Date?
    var checkOutTime: Date?
    
    init(workerUsername: String, workerName: String, date: Date, checkInTime: Date? = nil, checkOutTime: Date? = nil) {
        self.workerUsername = workerUsername
        self.workerName = workerName
        self.date = date
        self.checkInTime = checkInTime
        self.checkOutTime = checkOutTime
    }
    
    var isCheckedIn: Bool {
        checkInTime != nil
    }
    
    var isCheckedOut: Bool {
        checkOutTime != nil
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

