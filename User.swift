//
//  User.swift
//  AGN APP
//
//  Created by Hari Preeth P on 05/01/26.
//

import Foundation
import SwiftData

enum UserRole: String, Codable {
    case worker
    case owner
}

@Model
final class User {
    // For workers we use mobile number as the username; owners keep username/password
    var username: String
    var password: String
    var mobileNumber: String?
    var alternateMobile: String?
    var workerId: String?
    var workerCode: String?
    var role: String // "worker" or "owner"
    var name: String
    
    init(username: String, password: String, role: UserRole, name: String, mobileNumber: String? = nil, alternateMobile: String? = nil, workerId: String? = nil, workerCode: String? = nil) {
        self.username = username
        self.password = password
        self.role = role.rawValue
        self.name = name
        self.mobileNumber = mobileNumber
        self.alternateMobile = alternateMobile
        self.workerId = workerId
        self.workerCode = workerCode
    }
    
    var userRole: UserRole {
        get { UserRole(rawValue: role) ?? .worker }
        set { role = newValue.rawValue }
    }
}

