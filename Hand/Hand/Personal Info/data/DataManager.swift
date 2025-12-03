//
//  DataManager.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import Foundation
import CoreData
import UIKit

struct infoModel{
    var email:String
    var image:String
    var name:String
    var totalTime:Int16
    var times:Int16
}

let initialUserInfo:infoModel = infoModel(email: "123456778@qq.com",image: "avatar", name: "Kathleen",totalTime:0,times: 0)

struct trainModel{
    var type:String
    var timeSpend:Int16
    var timeRecord:Date
}

struct assessModel{
    var score:Double
    var updatedAt:Date
    var grade:String
}

class DataManager{
    // MARK: - 基本操作
    static let shared = DataManager()//单例模式
    
    lazy var persistentContainer:NSPersistentContainer = {
        let container = NSPersistentContainer(name: "Model")//名字要一致,这里是写模型的名字，不是此个项目的名字
        container.loadPersistentStores(completionHandler: {(storeDescription,error) in
            if let error = error as NSError?{
                print("未解决的错误 \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    func saveContext(){
        let context = persistentContainer.viewContext
        if context.hasChanges{
            do{
                try context.save()
            }catch{
                let nserror = error as NSError
                print("未解决的错误 \(nserror), \(nserror.userInfo)")
            }
        }
    }
    //取数据
    func fetch<T: NSFetchRequestResult>(fetchRequest: NSFetchRequest<T>) -> [T]? {
        let context = persistentContainer.viewContext
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Failed to fetch: \(error)")
            return nil
        }
    }
    // MARK: - UserInfo表操作
    //添加记录
    @discardableResult
    func addUserInfo(with info:infoModel)->UserInfo{
        let context = persistentContainer.viewContext
        let newInfo = UserInfo(context:context)
        newInfo.email = info.email
        newInfo.image = info.image
        newInfo.name = info.name
        newInfo.times = info.times
        newInfo.totalTime = info.totalTime
        newInfo.updatedAt = Date()
        self.saveContext()
        print("用户信息添加成功")//debug
        return newInfo
    }
    
    func fetchNewestUserInfo()->UserInfo{
        let fetchRequest: NSFetchRequest<UserInfo> = UserInfo.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        let datas = fetch(fetchRequest: fetchRequest)
        return (datas?.first)!
    }
    
    func deleteAllUserinfo(){
        let record:UserInfo = self.fetchNewestUserInfo()
        let context = persistentContainer.viewContext
        context.delete(record)
        do{
            try context.save()
        }catch{
            print("Failed to delete Collection:\(error)")
        }
    }
    // MARK: - TrainRecord表操作
    //添加记录
    @discardableResult
    func addTrainRecord(with info:trainModel)->TrainRecord{
        let context = persistentContainer.viewContext
        let newInfo = TrainRecord(context:context)
        newInfo.type = info.type
        newInfo.timeSpend = info.timeSpend
        newInfo.timeRecord = Date()
        self.saveContext()
        print("训练记录信息添加成功")//debug
        return newInfo
    }
    
    func fetchAllTrainRecord()->[TrainRecord]{
        let fetchRequest: NSFetchRequest<TrainRecord> = TrainRecord.fetchRequest()
        let datas = fetch(fetchRequest: fetchRequest)
        return datas ?? []
    }
    
    func deleteAllTrainRecord(){
        let records:[TrainRecord] = self.fetchAllTrainRecord()
        let context = persistentContainer.viewContext
        for record in records{
            context.delete(record)
            do{
                try context.save()
            }catch{
                print("Failed to delete Collection:\(error)")
            }
        }
    }
    
    // MARK: - AssessRecord表操作
    //添加记录
    @discardableResult
    func addAssessRecord(with info:assessModel)->AssessRecord{
        let context = persistentContainer.viewContext
        let newInfo = AssessRecord(context:context)
        newInfo.score = info.score
        newInfo.updateAt = info.updatedAt
        newInfo.grade = info.grade
        self.saveContext()
        print("评估记录信息添加成功")//debug
        return newInfo
    }
    
    func fetchAllAssessRecord()->[AssessRecord]{
        let fetchRequest: NSFetchRequest<AssessRecord> = AssessRecord.fetchRequest()
        let datas = fetch(fetchRequest: fetchRequest)
        return datas ?? []
    }
    
    func deleteAllAssessRecord(){
        let records:[AssessRecord] = self.fetchAllAssessRecord()
        let context = persistentContainer.viewContext
        for record in records{
            context.delete(record)
            do{
                try context.save()
            }catch{
                print("Failed to delete Collection:\(error)")
            }
        }
    }
}
