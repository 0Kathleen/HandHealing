//
//  OptionCell.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import UIKit

// 个人页面的中的CollectionCell

class OptionCell: UICollectionViewCell {
    private let horizontalMagrin:CGFloat = 20.0
    private let verticalMagrin:CGFloat = 16.0
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setupStyle()
        setupCell()
    }
    
    // MARK: - 配置方法
    func configure(with item: OptionItem) {
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        setupCell()
    }
    
    private func setupStyle(){
        contentView.backgroundColor = .blue
        contentView.layer.cornerRadius = 12
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.1
        contentView.layer.shadowRadius = 4
        contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
    }
    
    private func setupCell() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(arrowIcon)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        arrowIcon.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant:horizontalMagrin),
            titleLabel.widthAnchor.constraint(equalToConstant: 400),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: verticalMagrin),
            titleLabel.heightAnchor.constraint(equalToConstant: 25.0),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.widthAnchor.constraint(equalToConstant: 400),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.heightAnchor.constraint(equalToConstant: 15.0),
            
            arrowIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant:-horizontalMagrin),
            arrowIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            arrowIcon.widthAnchor.constraint(equalToConstant: 30),
            arrowIcon.heightAnchor.constraint(equalToConstant: 30),
        ])
    }
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 18)//加粗
        label.textColor = UIColor.primary
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.secondaryText
        return label
    }()
    
    private let arrowIcon: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName:"chevron.forward"), for: .normal)
        button.tintColor = UIColor.primary
        return button
    }()
}
