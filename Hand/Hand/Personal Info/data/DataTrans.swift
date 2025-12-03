//
//  DataTrans.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import Foundation
import CoreData
import UIKit

class DataTrans{
    static let shared = DataTrans()//单例模式
    
    func UserinfoToinfoModel(data:UserInfo)->infoModel{
        return infoModel(email: data.email!, image: data.image!, name: data.name!, totalTime: data.totalTime, times: data.times)
    }
    
    func TrainRecordtoTrainModel(data:[TrainRecord])->[trainModel]{
        return data.map{record in
            trainModel(type: record.type!, timeSpend: record.timeSpend,timeRecord: record.timeRecord!)
        }
    }
    
    func AssessRecordtoAssessModel(data:[AssessRecord])->[assessModel]{
        return data.map{record in
            assessModel(score: record.score, updatedAt: record.updateAt!,grade: record.grade!)
        }
    }
}
