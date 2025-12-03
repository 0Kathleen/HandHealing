//
//  RecordCVCell.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//
import UIKit

// 训练记录二级页面的collectionCell

class RecordCVCell:UICollectionViewCell{
    
    private let horizontalMagrin:CGFloat = 20.0
    private let verticalMagrin:CGFloat = 18.0
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setupStyle()
        setupCell()
    }
    
    func configure(with trainItem:trainModel) {
        switch trainItem.type{
        case "Num":
            titleLabel.text = "数字手势"
            break
        case "Common":
            titleLabel.text = "常用手势"
            break
        default:
            titleLabel.text = "手指独立训练"
            break
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        let stringDate = dateFormatter.string(from: trainItem.timeRecord)
        subtitleLabel.text = stringDate
        
        let minus = trainItem.timeSpend / 60
        let miao = trainItem.timeSpend % 60
        var timeString:String = ""
        if(minus>0){
            timeString = "\(minus) 分 \(miao)秒"
        }else{
            timeString = "\(miao)秒"
        }
        timeSpendLabel.text  = timeString
        
        setupCell()
    }
    
    func configure(with assessItem:assessModel) {
        
        titleLabel.text = assessItem.grade
        
        let formattedScore = String(format: "%.2f", assessItem.score)
        timeSpendLabel.text = formattedScore
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        let stringDate = dateFormatter.string(from: assessItem.updatedAt)
        subtitleLabel.text = stringDate
        setupCell()
    }
    
    private func setupStyle(){
        contentView.backgroundColor = .blue
        contentView.layer.cornerRadius = 12
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.1
        contentView.layer.shadowRadius = 4
        contentView.layer.shadowOffset = CGSize(width: 0, height: -2)
    }
    
    private func setupCell() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(timeSpendLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        timeSpendLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant:horizontalMagrin),
            titleLabel.widthAnchor.constraint(equalToConstant:200),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: verticalMagrin),
            titleLabel.heightAnchor.constraint(equalToConstant: 25.0),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.widthAnchor.constraint(equalToConstant:200),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            subtitleLabel.heightAnchor.constraint(equalToConstant: 15.0),
            
            timeSpendLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant:-horizontalMagrin),
            timeSpendLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            timeSpendLabel.widthAnchor.constraint(equalToConstant:120),
            timeSpendLabel.heightAnchor.constraint(equalToConstant: 40),
        ])
    }
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 18)//加粗
        label.textColor = UIColor.primary
        label.textAlignment = .left
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.secondaryText
        label.textAlignment = .left
        return label
    }()
    
    private let timeSpendLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18)
        label.textColor = UIColor.orange
        label.textAlignment = .right
        return label
    }()
}
