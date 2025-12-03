//
//  UserInfo+CoreDataProperties.swift
//  
//
//  Created by 陈爽 on 2025/4/19.
//
//

import Foundation
import CoreData


extension UserInfo {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserInfo> {
        return NSFetchRequest<UserInfo>(entityName: "UserInfo")
    }

    @NSManaged public var email: String?
    @NSManaged public var image: String?
    @NSManaged public var name: String?
    @NSManaged public var times: Int16
    @NSManaged public var totalTime: Int16
    @NSManaged public var updatedAt: Date?

}
