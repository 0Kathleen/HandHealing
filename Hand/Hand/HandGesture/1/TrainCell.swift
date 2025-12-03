//
//  TrainCell.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/26.
//

import UIKit

class TrainCell:UICollectionViewCell{
    
    var buttonClicked : (()->Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        //只会调用一次，当被实例化时调用
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews(){
        self.layer.cornerRadius = 16
        self.backgroundColor = .hexColor(hexValue: 0xF1FAFF)
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 2)
        self.layer.shadowOpacity = 0.12
        self.layer.shadowRadius = 12
        
        contentView.isUserInteractionEnabled = true

        contentView.addSubview(title)
        contentView.addSubview(subTitle)
        contentView.addSubview(starLabel)
        contentView.addSubview(button)
        
        title.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 26),
            title.widthAnchor.constraint(equalToConstant: 160),
            title.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 25),
            title.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        subTitle.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subTitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subTitle.widthAnchor.constraint(equalToConstant: 170),
            subTitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            subTitle.heightAnchor.constraint(equalToConstant: 16)
        ])
        
        starLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            starLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -26),
            starLabel.widthAnchor.constraint(equalToConstant: 85),
            starLabel.topAnchor.constraint(equalTo: title.topAnchor,constant: 5),
            starLabel.heightAnchor.constraint(equalToConstant: 21)
        ])
        
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: starLabel.leadingAnchor),
            button.widthAnchor.constraint(equalToConstant: 85),
            button.topAnchor.constraint(equalTo: starLabel.bottomAnchor, constant: 6),
            button.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    
    public func configure(withIndex index:Int){//负责文本的填充
        switch index {
        case 0:
            title.text = "手指数字表达"
            subTitle.text = "练习数字 1-9 手势表达"
            starLabel.text = "⭐"
        case 1:
            title.text = "日常手势表达"
            subTitle.text = "练习生活中常用的手势表达"
            starLabel.text = "⭐⭐"
        default:
            title.text = "单独手势表达"
            subTitle.text = "练习单个手指的手势表达"
            starLabel.text = "⭐⭐⭐"
        }
    }
    
    lazy var title:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .black
        return label
    }()
    lazy var subTitle:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .hexColor(hexValue: 0x6B7280)
        return label
    }()
    lazy var button:UIButton = {
        let button = UIButton()
        button.setTitleColor(.white, for: .normal)
        button.setTitle("开始训练", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        button.layer.cornerRadius = 8
        button.backgroundColor = .hexColor(hexValue: 0xFE9B4B)
        button.isUserInteractionEnabled = true
        button.addTarget(self, action: #selector(clickStartBtn), for: .touchUpInside)
        return button
    }()
    lazy var starLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        return label
    }()
    
    @objc func clickStartBtn() {
        buttonClicked?()
    }
}
