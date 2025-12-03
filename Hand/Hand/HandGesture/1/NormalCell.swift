//
//  NormalCell.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/21.
//

import UIKit

class NormalCell:UICollectionViewCell{
    
    var buttonClicked: ((Int) -> Void)?
    
    func configure(titleName: String) {
        title.text = titleName
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews(){
        setupStackView()
        self.contentView.backgroundColor = .clear
        self.contentView.addSubview(title)
        title.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor,constant: 6),
            title.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -6),
            title.topAnchor.constraint(equalTo: self.contentView.topAnchor),
            title.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        self.contentView.addSubview(bottomView)
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            bottomView.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            bottomView.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            bottomView.widthAnchor.constraint(equalTo: title.widthAnchor),
            bottomView.heightAnchor.constraint(equalToConstant: 70)
        ])
        
        bottomView.addSubview(horStackView)
        horStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            horStackView.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor,constant: 16),
            horStackView.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor,constant: -16),
            horStackView.topAnchor.constraint(equalTo: bottomView.topAnchor),
            horStackView.bottomAnchor.constraint(equalTo: bottomView.bottomAnchor)
        ])
    }
    
    private func setupStackView() {
        for i in 0...4 {
            let view = UIStackView()
            view.axis = .vertical
            view.distribution = .equalSpacing
            view.alignment  = .center
            view.translatesAutoresizingMaskIntoConstraints = false
            
            let button = UIButton()
            button.setImage(UIImage(systemName: "circle"), for: .normal)
            button.frame.size = CGSize(width: 30, height: 30)
            button.tag = i
            button.addTarget(self, action: #selector(clickCircleButton), for: .touchUpInside)
            view.addArrangedSubview(button)
            
            let label = UILabel()
            label.text = "\(i)"
            label.font = UIFont.boldSystemFont(ofSize: 12)
            label.textColor = UIColor.darkGray
            view.addArrangedSubview(label)
            horStackView.addArrangedSubview(view)
            
            NSLayoutConstraint.activate([
               view.widthAnchor.constraint(equalToConstant: 50), // 设置宽度
               view.heightAnchor.constraint(equalToConstant: 40) // 设置高度
             ])
        }
    }
    lazy var title:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = .boldSystemFont(ofSize: 20)
        label.textColor = .secondaryText
        return label
    }()
    lazy var bottomView:UIView = {
        let view = UIView()
        view.backgroundColor = .blue
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 1)
        view.layer.shadowOpacity = 0.12
        view.layer.shadowRadius = 6
        
        return view
    }()
    lazy var horStackView:UIStackView = {
        let view = UIStackView()
        view.axis = .horizontal
        view.distribution = .equalSpacing
        view.alignment  = .center
        return view
    }()
    
    @objc func clickCircleButton(_ sender: UIButton) {
        buttonClicked?(sender.tag)
        // 变更按钮填充颜色，确保只有一个按钮被选中
        print("here")
        for case let stackView as UIStackView in horStackView.arrangedSubviews {
            for case let button as UIButton in stackView.arrangedSubviews {
                if button == sender{
                    button.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                }else{
                    button.setImage(UIImage(systemName: "circle"), for: .normal)
                }
            }
        }
    }
    func setSelectedScore(_ score: Int) {
        print("set selected")
        for case let stackView as UIStackView in horStackView.arrangedSubviews {
            for case let button as UIButton in stackView.arrangedSubviews {
                if(button.tag==score){
                    button.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                }else{
                    button.setImage(UIImage(systemName: "circle"), for: .normal)
                }
            }
        }
    }

    func resetSelection() {
        print("reset")
        for case let stackView as UIStackView in horStackView.arrangedSubviews {
            for case let button as UIButton in stackView.arrangedSubviews {
                button.setImage(UIImage(systemName: "circle"), for: .normal)
            }
        }
    }
    
}
